import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:alma_desktop/core/errors/failures.dart';
import 'package:alma_desktop/core/services/paginator/paginator.dart';
import 'package:alma_desktop/core/services/desktop_notification_service.dart';
import 'package:alma_desktop/features/main/domain/entities/deal_message.dart';
import 'package:alma_desktop/features/main/domain/entities/deal.dart';

import 'package:alma_desktop/features/main/data/models/deal_model.dart';
import 'package:alma_desktop/features/main/presentation/controllers/chat_controller.dart';
import 'package:alma_desktop/presentation/travel_inquiries.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'live_workspace_test.dart' as fixtures;
import 'design_system/agent_design_system_test.dart' as catalog;
import 'package:alma_desktop/features/main/domain/repositories/main_repository.dart';

Future<ChatController> openChat(
  WidgetTester tester, {
  fixtures.TestRepository? repository,
}) async {
  catalog.desktopSize(tester, const Size(1440, 900));
  fixtures.setupWorkspace(repository ?? fixtures.TestRepository());
  Get.replace<DesktopNotificationService>(SilentNotifications());
  await tester.pumpWidget(
    fixtures.host(const Scaffold(body: TravelInquiries())),
  );
  await tester.pumpAndSettle();
  return Get.find<ChatController>();
}

class SilentNotifications extends DesktopNotificationService {
  @override
  Future<bool> notify({required String eventKey}) async => true;
}

class BatchRepository extends fixtures.TestRepository {
  final paths = <String?>[];
  @override
  Future<Either<Failure, DealMessage>> sendMessage({
    required int dealId,
    String? messageBody,
    String? messageType,
    required bool fromMe,
    String? mediaPath,
    int? locationId,
  }) async {
    paths.add(mediaPath);
    if (paths.length == 2) {
      return const Left(ServerFailure(message: 'Upload failed'));
    }
    return Right(
      fixtures.message(10 + paths.length, messageBody ?? '', fromMe: true),
    );
  }
}

class HistoryRepository extends fixtures.TestRepository {
  final older = Completer<Either<Failure, Paginator<DealMessage>>>();
  @override
  Future<Either<Failure, Paginator<DealMessage>>> getDealMessages(
    int id, {
    int page = 1,
    int perPage = 50,
    bool fullHistory = false,
  }) => page == 2
      ? older.future
      : super.getDealMessages(
          id,
          page: page,
          perPage: perPage,
          fullHistory: fullHistory,
        );
}

class PrivateInboxRepository extends HistoryRepository {
  List<Deal> visible = [fixtures.deal(1), fixtures.deal(2)];
  @override
  Future<Either<Failure, Paginator<Deal>>> getOpenDeals({
    int page = 1,
    int perPage = 15,
  }) async => Right(fixtures.testPage(visible));
}

class MessageActionsRepository extends fixtures.TestRepository {
  bool failEdit = false;
  int? deletedId;
  @override
  Future<Either<Failure, DealMessage>> updateMessage({
    required int messageId,
    String? messageBody,
    String? mediaUrl,
    String? mediaType,
  }) async => failEdit
      ? const Left(ServerFailure(message: 'Edit failed'))
      : Right(
          fixtures.message(
            1,
            messageBody ?? '',
            fromMe: true,
            editedAt: fixtures.date,
          ),
        );
  @override
  Future<Either<Failure, void>> deleteMessage({required int messageId}) async {
    deletedId = messageId;
    return const Right(null);
  }
}

Map<String, dynamic> receipt(int status) => {
  'deal': {'id': 1},
  'message': {
    'id': 'msg_1',
    'db_id': 1,
    'from_me': true,
    'status': status,
    'timestamp': fixtures.date.millisecondsSinceEpoch ~/ 1000,
    'message_body': 'Reply for customer 1',
    'message_type': 'conversation',
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(catalog.loadCatalogFonts);
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  testWidgets(
    'a content-free transfer drops drafts, selection and an in-flight history page',
    (tester) async {
      final repository = PrivateInboxRepository();
      final chat = await openChat(tester, repository: repository);
      await chat.selectDeal(fixtures.deal(1));
      chat.messageController.text = 'private draft';
      chat.hasOlderMessages = true;
      final pending = chat.loadOlderMessages();
      repository.visible = [fixtures.deal(2)];

      chat.handleRealtimeDealUpdate({
        'action_type': 'transferred',
        'deal_id': 1,
        'previous_user_id': 1,
      });
      repository.older.complete(
        Right(fixtures.testPage([fixtures.message(1, 'Private old answer')])),
      );
      await pending;
      await tester.pumpAndSettle();

      expect(chat.selectedDeal, isNull);
      expect(chat.allDeals.map((d) => d.id), isNot(contains(1)));
      expect(chat.messages, isEmpty);
      expect(chat.messageController.text, isEmpty);
      await chat.selectDeal(fixtures.deal(1));
      expect(chat.selectedDeal, isNull);
    },
  );

  testWidgets('an audience change rebuilds the visible queue from the API', (
    tester,
  ) async {
    final repository = PrivateInboxRepository();
    final chat = await openChat(tester, repository: repository);
    await chat.selectDeal(fixtures.deal(1));
    repository.visible = [fixtures.deal(2)];
    chat.handleRealtimeDealUpdate({'action_type': 'visibility_changed'});
    await tester.pumpAndSettle();
    expect(chat.allDeals.map((d) => d.id), [2]);
    expect(chat.selectedDeal?.id, 2);
    expect(chat.messages.map((m) => m.messageBody), ['Reply for customer 2']);
  });

  testWidgets(
    'message edits stay recoverable on failure and supported deletes remove the message',
    (tester) async {
      final repository = MessageActionsRepository();
      final chat = await openChat(tester, repository: repository);
      final original = fixtures.message(1, 'Original', fromMe: true, status: 4);
      chat.messages = [original];
      chat.startEditingMessage(original);
      chat.messageController.text = 'Corrected';
      repository.failEdit = true;
      await chat.sendCurrentMessage();
      expect(chat.editingMessage, original);
      expect(chat.messageController.text, 'Corrected');
      repository.failEdit = false;
      await chat.sendCurrentMessage();
      expect(chat.messages.single.messageBody, 'Corrected');
      expect(chat.editingMessage, isNull);
      expect(chat.canEditMessage(chat.messages.single), isFalse);
      await chat.deleteMessage(chat.messages.single);
      expect(chat.messages, isEmpty);
      expect(repository.deletedId, 1);
      final cloudMessage = fixtures.message(
        2,
        'Cloud reply',
        fromMe: true,
        providerId: 'wamid.test',
      );
      expect(chat.canEditMessage(cloudMessage), isFalse);
      expect(chat.canDeleteMessage(cloudMessage), isFalse);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'retry after a partial batch sends only the remaining attachment',
    (tester) async {
      final repository = BatchRepository();
      final chat = await openChat(tester, repository: repository);
      chat.messageController.text = 'Caption';
      chat.selectedAttachments = [
        File('/tmp/first.pdf'),
        File('/tmp/second.pdf'),
      ];
      await chat.sendCurrentMessage();
      expect(chat.selectedAttachments.map((file) => file.path), [
        '/tmp/second.pdf',
      ]);
      expect(chat.messageController.text, isEmpty);
      expect(
        chat.messages.any((message) => message.messageBody == 'Caption'),
        isTrue,
      );
      await chat.sendCurrentMessage();
      expect(repository.paths, [
        '/tmp/first.pdf',
        '/tmp/second.pdf',
        '/tmp/second.pdf',
      ]);
      expect(chat.selectedAttachments, isEmpty);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'older messages arriving after switching customers stay in their own conversation',
    (tester) async {
      final repository = HistoryRepository();
      final chat = await openChat(tester, repository: repository);
      chat.hasOlderMessages = true;
      final loading = chat.loadOlderMessages();
      await chat.selectDeal(fixtures.deal(2));
      repository.older.complete(
        Right(fixtures.testPage([fixtures.message(1, 'Old customer one')])),
      );
      await loading;
      expect(chat.messages.every((message) => message.dealId == 2), isTrue);
    },
  );

  testWidgets(
    'closed and lost conversations never reappear in active inquiries',
    (tester) async {
      final chat = await openChat(tester);
      for (final status in ['won', 'lost']) {
        final closed = DealModel.fromJson({
          ...DealModel.fromDealWithLastMessage(fixtures.deal(1), null).toJson(),
          'status': status,
          'is_open': false,
          'is_won': status == 'won',
          'is_lost': status == 'lost',
        });
        await chat.selectDeal(closed);
        expect(chat.filteredDeals.any((deal) => deal.id == 1), isFalse);
        // Closed conversations may be viewed from the Deals archive.
        expect(chat.selectedDeal?.id, 1);
      }
    },
  );

  testWidgets('Enter sends once and Shift Enter inserts a line at the cursor', (
    tester,
  ) async {
    final chat = await openChat(tester);
    final field = find.descendant(
      of: find.byKey(const ValueKey('live-message-composer')),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'Hello');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(chat.messageController.text, 'Hello\n');
    expect((Get.find<MainRepository>() as fixtures.TestRepository), isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chat.messageController.text, isEmpty);
    expect(
      (Get.find<MainRepository>() as fixtures.TestRepository).sentBody,
      'Hello',
    );
  });

  testWidgets(
    'read receipts replace messages without duplicate bubbles or state regression',
    (tester) async {
      final chat = await openChat(tester);
      chat.messages = [
        fixtures.message(1, 'Reply for customer 1', fromMe: true),
      ];
      chat.handleRealtimeMessage(receipt(4));
      chat.handleRealtimeMessage(receipt(2));
      await tester.pump();
      expect(chat.messages, hasLength(1));
      expect(chat.messages.single.status, 4);
      expect(chat.messages.single.messageId, '1');
      expect(find.byTooltip('Read'), findsOneWidget);
    },
  );

  testWidgets('new inquiry has a visible marker until opened', (tester) async {
    final chat = await openChat(tester);
    chat.handleRealtimeDealUpdate({
      'action_type': 'new',
      'deal': DealModel.fromDealWithLastMessage(
        fixtures.deal(3),
        null,
      ).toJson(),
    });
    await tester.pumpAndSettle();
    expect(find.text('New inquiry'), findsOneWidget);
    await tester.tap(find.text('Unread (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Customer 3'), findsOneWidget);
    expect(find.text('Customer 2'), findsNothing);
    await chat.selectDeal(chat.allDeals.firstWhere((deal) => deal.id == 3));
    await tester.pumpAndSettle();
    expect(find.text('New inquiry'), findsNothing);
    expect(find.text('All caught up'), findsOneWidget);
  });

  testWidgets(
    'text paste replaces selected text and message copy uses the system clipboard',
    (tester) async {
      final chat = await openChat(tester);
      String clipboardText = '';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboardText = call.arguments['text'] as String;
          }
          if (call.method == 'Clipboard.getData') {
            return {'text': clipboardText};
          }
          if (call.method == 'Clipboard.hasStrings') {
            return {'value': clipboardText.isNotEmpty};
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('pasteboard'),
        (call) async => call.method == 'files' ? <String>[] : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('pasteboard'),
          null,
        ),
      );
      await Clipboard.setData(const ClipboardData(text: 'customer'));
      chat.messageController.value = const TextEditingValue(
        text: 'Hello team',
        selection: TextSelection(baseOffset: 6, extentOffset: 10),
      );
      await chat.pasteFromClipboard();
      expect(chat.messageController.text, 'Hello customer');
      await tester.tap(find.byTooltip('Message actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy text'));
      await tester.pumpAndSettle();
      expect(
        (await Clipboard.getData(Clipboard.kTextPlain))?.text,
        'Reply for customer 1',
      );
    },
  );

  testWidgets('inbox layout remains readable in English Arabic and dark mode', (
    tester,
  ) async {
    final chat = await openChat(tester);
    chat.handleRealtimeDealUpdate({
      'action_type': 'new',
      'deal': DealModel.fromDealWithLastMessage(
        fixtures.deal(3),
        null,
      ).toJson(),
    });
    for (final locale in [const Locale('en', 'US'), const Locale('ar', 'SA')]) {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        catalog.desktopSize(
          tester,
          locale.languageCode == 'ar'
              ? const Size(1280, 720)
              : const Size(1440, 900),
        );
        await tester.pumpWidget(
          fixtures.host(
            const Scaffold(body: TravelInquiries()),
            locale: locale,
            brightness: brightness,
            scale: locale.languageCode == 'ar' ? 1.25 : 1,
          ),
        );
        unawaited(Get.updateLocale(locale));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(find.byType(TravelInquiries)),
        ).clearSnackBars();
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(
          find.text(locale.languageCode == 'ar' ? 'طلب جديد' : 'New inquiry'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await catalog.savePreview(
          tester,
          'inbox-${locale.languageCode}-${brightness.name}-fixtures',
        );
      }
    }
  });

  testWidgets('Ctrl V attaches clipboard images and preserves typed text', (
    tester,
  ) async {
    final chat = await openChat(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('pasteboard'),
      (call) async => call.method == 'files'
          ? <String>[]
          : base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
            ),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('pasteboard'),
        null,
      ),
    );
    final field = find.descendant(
      of: find.byKey(const ValueKey('live-message-composer')),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'Caption');
    await tester.runAsync(() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(chat.selectedAttachments, hasLength(1));
    expect(chat.messageController.text, 'Caption');
  });
}
