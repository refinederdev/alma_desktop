import 'dart:async';
import 'package:alma_desktop/core/api/api_consumer.dart';
import 'package:alma_desktop/core/api/dio_consumer.dart';
import 'package:alma_desktop/core/services/app_update_service.dart';
import 'package:alma_desktop/core/services/message_media_service.dart';
import 'package:alma_desktop/features/main/presentation/controllers/update_controller.dart';
import 'package:alma_desktop/features/main/domain/entities/notification.dart'
    as crm;
import 'package:dio/dio.dart';
import 'package:alma_desktop/core/config/app_routes.dart';
import 'package:alma_desktop/core/config/injector_container.dart';
import 'package:alma_desktop/core/errors/failures.dart';
import 'package:alma_desktop/core/lang/languages.dart';
import 'package:alma_desktop/core/services/desktop_notification_service.dart';
import 'package:alma_desktop/core/services/paginator/paginator.dart';
import 'package:alma_desktop/design_system/foundation/agent_theme.dart';
import 'package:alma_desktop/features/auth/domain/entities/login_response.dart';
import 'package:alma_desktop/features/auth/domain/entities/user.dart';
import 'package:alma_desktop/features/auth/domain/repositories/auth_repository.dart';
import 'package:alma_desktop/features/auth/domain/usecases/login_use_case.dart';
import 'package:alma_desktop/features/auth/presentation/controllers/login_controller.dart';
import 'package:alma_desktop/features/global/domain/repositories/global_repository.dart';
import 'package:alma_desktop/features/global/domain/usecases/check_if_user_is_logged_in_use_case.dart';
import 'package:alma_desktop/features/global/presentation/controllers/global_controller.dart';
import 'package:alma_desktop/features/main/domain/entities/attendance.dart';
import 'package:alma_desktop/features/main/domain/entities/attendance_time_total.dart';
import 'package:alma_desktop/features/main/domain/entities/attendance_weekly_stat.dart';
import 'package:alma_desktop/features/main/domain/entities/crm_session.dart';
import 'package:alma_desktop/features/main/domain/entities/deal.dart';
import 'package:alma_desktop/features/main/domain/entities/deal_message.dart';
import 'package:alma_desktop/features/main/domain/entities/deal_stats.dart';
import 'package:alma_desktop/features/main/domain/entities/message_line_chart_data.dart';
import 'package:alma_desktop/features/main/domain/entities/message_stats.dart';
import 'package:alma_desktop/features/main/domain/repositories/main_repository.dart';
import 'package:alma_desktop/features/main/presentation/controllers/chat_controller.dart';
import 'package:alma_desktop/features/main/presentation/controllers/main_controller.dart';
import 'package:alma_desktop/presentation/travel_entry.dart';
import 'package:alma_desktop/presentation/travel_workspace.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'design_system/agent_design_system_test.dart' as catalog;

final date = DateTime(2026, 10, 14, 9);
Deal deal(int id) => Deal(
  id: id,
  crmSessionId: 1,
  userId: 1,
  contactName: 'Customer $id',
  contactPhone: '+24912345678$id',
  title: 'Inquiry $id',
  status: 'open',
  routingAttempts: 0,
  totalPaid: 75,
  pendingPaymentsCount: 1,
  isOpen: true,
  isWon: false,
  isLost: false,
  isAssigned: true,
  createdAt: date,
  updatedAt: date,
);
DealMessage message(int dealId, String text, {bool fromMe = false}) =>
    DealMessage(
      id: dealId,
      dealId: dealId,
      crmSessionId: 1,
      messageId: '$dealId',
      fromMe: fromMe,
      isAutoWelcome: false,
      isWorkflowMessage: false,
      remoteJid: '',
      cleanedSenderPn: '',
      messageTimestamp: date.millisecondsSinceEpoch ~/ 1000,
      broadcast: false,
      messageType: 'conversation',
      messageTypeDisplay: 'Text',
      messageBody: text,
      hasMediaContent: false,
      status: 2,
      crmSession: CrmSession(
        id: 1,
        sessionId: 'test',
        userId: 1,
        contactGroupId: 1,
        apiKey: '',
        status: 'active',
        createdAt: date,
        updatedAt: date,
      ),
      createdAt: date,
      updatedAt: date,
    );
Paginator<T> testPage<T>(List<T> data) => Paginator(
  data: data,
  currentPage: 1,
  perPage: 30,
  total: data.length,
  lastPage: 1,
  hasMorePages: false,
);

class FakeGlobalRepository implements GlobalRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestGlobal extends GlobalController {
  TestGlobal()
    : super(
        checkIfUserIsLoggedInUseCase: CheckIfUserIsLoggedInUseCase(
          globalRepository: FakeGlobalRepository(),
        ),
      );
  @override
  // This fixture replaces startup I/O with an already resolved session.
  // ignore: must_call_super
  void onInit() {
    authReady = Future.value();
    currentLocale = const Locale('en', 'US');
    user = User(
      id: 1,
      firstName: 'Test',
      lastName: 'Agent',
      fullName: 'Test Agent',
      email: 'test@example.com',
      phone: '',
      language: 'en',
      isActive: true,
      roles: const ['agent'],
      createdAt: date,
      updatedAt: date,
    );
  }
}

class TestRepository implements MainRepository {
  Completer<Either<Failure, DealMessage>>? pendingSend;
  int? sentDealId;
  String? sentBody;
  bool failMessages = false;
  @override
  Future<Either<Failure, Paginator<Deal>>> getOpenDeals({
    int page = 1,
    int perPage = 15,
  }) async => Right(testPage([deal(1), deal(2)]));
  @override
  Future<Either<Failure, Paginator<Deal>>> getWonDeals({
    int page = 1,
    int perPage = 15,
  }) async => Right(testPage([]));
  @override
  Future<Either<Failure, Paginator<Deal>>> getLostDeals({
    int page = 1,
    int perPage = 15,
  }) async => Right(testPage([]));
  @override
  Future<Either<Failure, Paginator<DealMessage>>> getDealMessages(
    int id, {
    int page = 1,
    int perPage = 50,
    bool fullHistory = false,
  }) async => failMessages
      ? const Left(ServerFailure(message: 'Network unavailable'))
      : Right(testPage([message(id, 'Reply for customer $id')]));
  @override
  Future<Either<Failure, DealMessage>> sendMessage({
    required int dealId,
    String? messageBody,
    String? messageType,
    required bool fromMe,
    String? mediaPath,
    int? locationId,
  }) async {
    sentDealId = dealId;
    sentBody = messageBody;
    return pendingSend == null
        ? Right(message(dealId, messageBody ?? '', fromMe: true))
        : pendingSend!.future;
  }

  @override
  Future<Either<Failure, DealStats>> getDealsStats() async => const Right(
    DealStats(totalCount: 23, openCount: 17, wonCount: 5, lostCount: 1),
  );
  @override
  Future<Either<Failure, MessageStats>> getMessagesStats() async => const Right(
    MessageStats(totalMessages: 86, sent: 39, received: 47, replyRate: 83),
  );
  @override
  Future<Either<Failure, AttendanceTimeTotal>> getTodayTotal() async =>
      const Right(
        AttendanceTimeTotal(totalSeconds: 1200, formattedTotalTime: '00:20'),
      );
  @override
  Future<Either<Failure, AttendanceTimeTotal>> getWeekTotal() =>
      getTodayTotal();
  @override
  Future<Either<Failure, List<AttendanceWeeklyStat>>> getWeeklyStats() async =>
      const Right([]);
  @override
  Future<Either<Failure, List<MessageLineChartData>>>
  getMessagesLineChart() async =>
      Right([MessageLineChartData(date: date, sent: 39, received: 47)]);
  @override
  Future<Either<Failure, Attendance>> getAttendanceStatus() async => Right(
    Attendance(
      id: 1,
      userId: 1,
      date: date,
      status: 'checked_out',
      isClockedIn: false,
      totalSeconds: 1200,
      createdAt: date,
      updatedAt: date,
    ),
  );
  @override
  Future<Either<Failure, Paginator<crm.Notification>>> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async => Right(testPage([]));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestUpdateService extends AppUpdateService {
  @override
  Future<String> getCurrentVersion() async => '0.1.14';
  @override
  Future<UpdateInfo> checkForUpdate() async => UpdateInfo(
    currentVersion: '0.1.14',
    latestVersion: '0.1.14',
    downloadUrl: null,
    releaseNotes: '',
  );
}

class TestAuth implements AuthRepository {
  int attempts = 0;
  String? capturedPassword;
  @override
  Future<Either<Failure, LoginResponse>> login({
    required String password,
    String? phone,
    String? email,
  }) async {
    attempts++;
    capturedPassword = password;
    return const Left(ServerFailure(message: 'Credentials rejected'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget host(
  Widget child, {
  Locale locale = const Locale('en', 'US'),
  Brightness brightness = Brightness.light,
  double scale = 1,
}) => GetMaterialApp(
  locale: locale,
  theme: AgentTheme.build(locale: locale, brightness: brightness),
  translations: Languages(),
  supportedLocales: const [Locale('en', 'US'), Locale('ar', 'SA')],
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(1440, 900),
      textScaler: TextScaler.linear(scale),
    ),
    child: RepaintBoundary(key: const ValueKey('capture'), child: child),
  ),
);

void setupWorkspace(TestRepository repository) {
  Get.put<MainRepository>(repository);
  Get.put<AuthRepository>(TestAuth());
  Get.put<GlobalController>(TestGlobal());
  Get.put<DesktopNotificationService>(DesktopNotificationService());
  Get.put(Dio());
  Get.put<ApiConsumer>(DioConsumer(client: Get.find()));
  MainFeatureInjector.init();
  AuthFeatureInjector.init();
  CallsFeatureInjector.init();
  Get.put<UpdateController>(
    UpdateController(updateService: TestUpdateService()),
  );
  AppRoutes.routes
      .firstWhere((route) => route.name == AppRoutes.main)
      .binding!
      .dependencies();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(catalog.loadCatalogFonts);
  setUp(() => Get.testMode = true);
  tearDown(() async {
    Get.reset();
  });
  test('attachment credentials are scoped to the CRM origin', () {
    expect(
      MessageMediaService.headers(
        Uri.parse('https://almacrm.com/storage/file'),
        'test-token',
      ),
      {'Authorization': 'Bearer test-token'},
    );
    expect(
      MessageMediaService.headers(
        Uri.parse('https://cdn.example.com/file'),
        'test-token',
      ),
      isEmpty,
    );
    expect(
      MessageMediaService.headers(
        Uri.parse('http://almacrm.com/storage/file'),
        'test-token',
      ),
      isEmpty,
    );
    expect(
      MessageMediaService.resolve('/storage/image.png').toString(),
      'https://almacrm.com/storage/image.png',
    );
  });
  testWidgets(
    'production dashboard displays repository data and has no sample fixtures',
    (tester) async {
      catalog.desktopSize(tester, const Size(1440, 900));
      setupWorkspace(TestRepository());
      await tester.pumpWidget(host(const TravelWorkspace()));
      await tester.pumpAndSettle();
      expect(find.text('17'), findsOneWidget);
      expect(find.text('39'), findsOneWidget);
      expect(find.text('83%'), findsOneWidget);
      expect(find.text('42'), findsNothing);
      expect(find.text('Sample data'), findsNothing);
      expect(find.text('Customer 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(TravelWorkspace));
      await tester.runAsync(() async {
        for (final asset in [
          'assets/images/alma-full-logo.png',
          'assets/images/aviation/plane-v2.png',
          'assets/images/aviation/headset-v2.png',
          'assets/images/aviation/luggage-v2.png',
        ]) {
          await precacheImage(AssetImage(asset), context);
        }
        await precacheImage(
          const ResizeImage(
            AssetImage('assets/images/aviation/plane-v2.png'),
            width: 920,
          ),
          context,
        );
      });
      await tester.pumpAndSettle();
      await catalog.savePreview(tester, 'live-workspace-test-fixtures');
    },
  );
  testWidgets(
    'live inquiry preserves separate drafts and a completed send never clears another customer',
    (tester) async {
      catalog.desktopSize(tester, const Size(1440, 900));
      final repository = TestRepository();
      setupWorkspace(repository);
      await tester.pumpWidget(host(const TravelWorkspace()));
      await tester.pumpAndSettle();
      Get.find<MainController>().changeView(2);
      await tester.pumpAndSettle();
      final chat = Get.find<ChatController>();
      chat.messageController.text = 'Draft one';
      await chat.selectDeal(deal(2));
      chat.messageController.text = 'Draft two';
      await chat.selectDeal(deal(1));
      expect(chat.messageController.text, 'Draft one');
      repository.pendingSend = Completer();
      final sending = chat.sendCurrentMessage();
      expect(repository.sentDealId, 1);
      expect(repository.sentBody, 'Draft one');
      await chat.selectDeal(deal(2));
      expect(chat.messageController.text, 'Draft two');
      repository.pendingSend!.complete(
        Right(message(1, 'Draft one', fromMe: true)),
      );
      await sending;
      expect(chat.messageController.text, 'Draft two');
      expect(chat.messages.every((message) => message.dealId == 2), isTrue);
      await chat.selectDeal(deal(1));
      expect(chat.messageController.text, isEmpty);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('failed live send retains the reply for retry', (tester) async {
    catalog.desktopSize(tester, const Size(1280, 720));
    final repository = TestRepository();
    setupWorkspace(repository);
    await tester.pumpWidget(host(const TravelWorkspace()));
    await tester.pumpAndSettle();
    Get.find<MainController>().changeView(2);
    await tester.pumpAndSettle();
    final chat = Get.find<ChatController>();
    chat.messageController.text = 'Keep this draft';
    repository.pendingSend = Completer();
    final sending = chat.sendCurrentMessage();
    repository.pendingSend!.complete(
      const Left(ServerFailure(code: 400, message: 'Network unavailable')),
    );
    await sending;
    expect(chat.messageController.text, 'Keep this draft');
    expect(chat.isSendingMessage, isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Network unavailable'), findsWidgets);
  });
  testWidgets(
    'every live workspace page fits 720p in both languages at enlarged text',
    (tester) async {
      catalog.desktopSize(tester, const Size(1280, 720));
      setupWorkspace(TestRepository());
      for (final locale in [
        const Locale('en', 'US'),
        const Locale('ar', 'SA'),
      ]) {
        await tester.pumpWidget(
          host(const TravelWorkspace(), locale: locale, scale: 1.5),
        );
        await tester.pumpAndSettle();
        for (final index in [0, 1, 2, 3, 4, 5, 6]) {
          Get.find<MainController>().changeView(index);
          await tester.pump();
          await tester.pump(const Duration(seconds: 2));
          expect(
            find.byType(CircularProgressIndicator),
            findsNothing,
            reason: 'Page $index should finish its fixture request, $locale',
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Page $index, $locale',
          );
        }
      }
    },
  );
  testWidgets(
    'live login validates input and retains credentials after a failure',
    (tester) async {
      catalog.desktopSize(tester, const Size(1280, 720));
      final auth = TestAuth();
      final global = Get.put<GlobalController>(TestGlobal());
      final login = Get.put(
        LoginController(
          loginUseCase: LoginUseCase(authRepository: auth),
          globalController: global,
        ),
      );
      await tester.pumpWidget(host(const TravelLogin()));
      await tester.pumpAndSettle();
      await login.login();
      expect(auth.attempts, 0);
      login.emailController.text = 'agent@example.com';
      login.passwordController.text = '  secret  ';
      await login.login();
      await tester.pumpAndSettle();
      expect(auth.attempts, 1);
      expect(auth.capturedPassword, '  secret  ');
      expect(login.emailController.text, 'agent@example.com');
      expect(login.passwordController.text, '  secret  ');
      expect(login.isLoading, isFalse);
      expect(find.text('Credentials rejected'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await catalog.savePreview(tester, 'live-login');
    },
  );
}
