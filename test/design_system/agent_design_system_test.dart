import 'dart:io';
import 'dart:ui' as ui;

import 'package:alma_desktop/design_system/catalog/agent_catalog.dart';
import 'package:alma_desktop/design_system/catalog/catalog_strings.dart';
import 'package:alma_desktop/design_system/components/agent_controls.dart';
import 'package:alma_desktop/design_system/components/aviation_motion.dart';
import 'package:alma_desktop/design_system/foundation/agent_palette.dart';
import 'package:alma_desktop/design_system/foundation/agent_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return ((first > second ? first : second) + .05) /
      ((first < second ? first : second) + .05);
}

Future<void> loadCatalogFonts() async {
  for (final (family, path) in [
    ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    (
      'PlusJakartaSans',
      'assets/fonts/agent/plus-jakarta-sans/PlusJakartaSans.ttf',
    ),
    (
      'NotoSansArabic',
      'assets/fonts/agent/noto-sans-arabic/NotoSansArabic.ttf',
    ),
  ]) {
    final loader = FontLoader(family)..addFont(rootBundle.load(path));
    await loader.load();
  }
}

Future<void> cacheAviationArt(WidgetTester tester) async {
  final context = tester.element(find.byType(AgentCatalog));
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage('assets/images/alma-full-logo.png'),
      context,
    );
    for (final (path, width) in [
      (aircraftAsset, 920),
      (aircraftAsset, 180),
      (aircraftAsset, 160),
      (aircraftAsset, 240),
      (headsetAsset, 180),
      (headsetAsset, 420),
      (luggageAsset, 180),
    ]) {
      await precacheImage(ResizeImage(AssetImage(path), width: width), context);
    }
  });
}

void desktopSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> savePreview(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final output = File('build/ui-rebuild-previews/$name.png');
    await output.parent.create(recursive: true);
    await output.writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadCatalogFonts);

  test('agent labels are available in both languages', () {
    expect(catalogArabic.keys.toSet(), catalogEnglish.keys.toSet());
  });

  for (final brightness in Brightness.values) {
    test(
      '${brightness.name} text status and control colors meet contrast targets',
      () {
        final p = AgentPalette.forBrightness(brightness);
        for (final (text, background) in [
          (p.text, p.surface),
          (p.textSecondary, p.surface),
          (p.text, p.canvas),
          (p.textSecondary, p.canvas),
          (p.text, p.selection),
          (p.textSecondary, p.selection),
          (p.onPrimary, p.primary),
          (p.onPrimary, p.primaryHovered),
          (p.selectionText, p.selection),
          (p.positive, p.positiveBackground),
          (p.warning, p.warningBackground),
          (p.danger, p.dangerBackground),
          (p.info, p.infoBackground),
          (p.text, p.heroStart),
          (p.textSecondary, p.heroStart),
          (p.selectionText, p.heroStart),
          (p.shellText, p.shellStart),
          (p.shellMuted, p.shellStart),
        ]) {
          expect(
            contrast(text, background),
            greaterThanOrEqualTo(4.5),
            reason: '$brightness text $text on $background',
          );
        }
        expect(contrast(p.controlBorder, p.surface), greaterThanOrEqualTo(3));
        expect(contrast(p.focus, p.surface), greaterThanOrEqualTo(3));
        expect(contrast(p.focus, p.selection), greaterThanOrEqualTo(3));
      },
    );
  }

  testWidgets(
    'busy action cannot be submitted and reduced motion stops its spinner',
    (tester) async {
      var submitted = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AgentTheme.build(brightness: Brightness.light),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: AgentButton(
                label: 'Save changes',
                busy: true,
                busyLabel: 'Saving changes',
                onPressed: () => submitted++,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Saving changes'));
      expect(submitted, 0);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Saving changes'), findsOneWidget);
    },
  );

  testWidgets(
    'field keeps its label and value during validation and supports keyboard navigation',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var submitted = 0;
      Future<void> render(String? error) => tester.pumpWidget(
        MaterialApp(
          theme: AgentTheme.build(brightness: Brightness.light),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AgentTextField(
                    label: 'Email address',
                    controller: controller,
                    error: error,
                  ),
                  AgentButton(
                    label: 'Save changes',
                    onPressed: () => submitted++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await render(null);
      await tester.enterText(find.byType(TextField), 'unfinished@');
      await render('Enter a valid email address.');
      expect(controller.text, 'unfinished@');
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(submitted, 1);
    },
  );

  testWidgets(
    'sample customer drafts stay with their inquiry and sending clears only the selected draft',
    (tester) async {
      desktopSize(tester, const Size(1440, 900));
      await tester.pumpWidget(
        const AgentCatalogApp(initialPage: CatalogPage.patterns),
      );
      await tester.pumpAndSettle();
      final reply = find.descendant(
        of: find.byKey(const ValueKey('draft-0')),
        matching: find.byType(TextField),
      );
      await tester.enterText(reply, 'Please confirm the preferred dates.');
      await tester.tap(find.byKey(const ValueKey('inquiry-1')));
      await tester.pump();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('draft-1')),
          matching: find.byType(TextField),
        ),
        'How many travelers?',
      );
      await tester.tap(find.byKey(const ValueKey('inquiry-0')));
      await tester.pump();
      expect(
        tester.widget<TextField>(reply).controller!.text,
        'Please confirm the preferred dates.',
      );
      await tester.tap(find.byKey(const ValueKey('send-preview-reply')));
      await tester.pump();
      expect(tester.widget<TextField>(reply).controller!.text, isEmpty);
      expect(find.text('Please confirm the preferred dates.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('inquiry-1')));
      await tester.pump();
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const ValueKey('draft-1')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        'How many travelers?',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'catalog renders every page in both directions at desktop widths and enlarged text',
    (tester) async {
      desktopSize(tester, const Size(1440, 900));
      for (final size in [
        const Size(1280, 720),
        const Size(1440, 900),
        const Size(1920, 1080),
      ]) {
        tester.view.physicalSize = size;
        for (final locale in [const Locale('en'), const Locale('ar')]) {
          await tester.pumpWidget(
            AgentCatalogApp(
              key: ValueKey('$size-${locale.languageCode}'),
              initialLocale: locale,
            ),
          );
          await tester.pumpAndSettle();
          final context = tester.element(find.byType(AgentCatalog));
          expect(
            Directionality.of(context),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          for (final page in CatalogPage.values) {
            await tester.ensureVisible(
              find.byKey(ValueKey('page-${page.name}')),
            );
            await tester.tap(find.byKey(ValueKey('page-${page.name}')));
            // Components includes an intentional indeterminate busy state.
            await tester.pump(const Duration(milliseconds: 250));
            expect(
              tester.takeException(),
              isNull,
              reason: '$size $locale ${page.name}',
            );
          }
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        }
      }
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    },
  );

  testWidgets(
    'render English and Arabic catalog previews with packaged fonts',
    (tester) async {
      desktopSize(tester, const Size(1440, 900));
      for (final (locale, brightness, name) in [
        (const Locale('en'), Brightness.light, 'aviation-dashboard-en'),
        (const Locale('ar'), Brightness.light, 'aviation-dashboard-ar'),
        (const Locale('en'), Brightness.dark, 'aviation-dashboard-dark'),
      ]) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('capture'),
            child: AgentCatalogApp(
              key: ValueKey(name),
              initialLocale: locale,
              initialBrightness: brightness,
            ),
          ),
        );
        await cacheAviationArt(tester);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await savePreview(tester, name);
      }
    },
  );
}
