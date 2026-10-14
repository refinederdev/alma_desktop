import 'package:alma_desktop/design_system/catalog/agent_catalog.dart';
import 'package:alma_desktop/design_system/catalog/aviation_preview_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'agent_design_system_test.dart' as catalog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(catalog.loadCatalogFonts);

  testWidgets(
    'dashboard opens the selected inquiry and flight transitions keep navigation usable',
    (tester) async {
      catalog.desktopSize(tester, const Size(1440, 900));
      await tester.pumpWidget(const AgentCatalogApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dashboard-inquiry-1')));
      await tester.pump();
      expect(find.byKey(const ValueKey('draft-1')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('plane-page-transition')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('page-calls')));
      await tester.pump();
      expect(find.byType(CallPreview), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('plane-page-transition')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reduced motion omits flight transitions and disables replay', (
    tester,
  ) async {
    catalog.desktopSize(tester, const Size(1440, 900));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const AgentCatalogApp());
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('replay-takeoff')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('page-patterns')));
    await tester.pump();
    expect(find.byKey(const ValueKey('plane-page-transition')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  if (const bool.fromEnvironment('CAPTURE_AVIATION_MOTION')) {
    testWidgets('capture takeoff and navigation animation for review', (
      tester,
    ) async {
      catalog.desktopSize(tester, const Size(1440, 900));
      await tester.pumpWidget(
        const RepaintBoundary(
          key: ValueKey('capture'),
          child: AgentCatalogApp(),
        ),
      );
      await catalog.cacheAviationArt(tester);
      await tester.pumpAndSettle();
      var frame = 0;
      Future<void> capture(int count) async {
        for (var i = 0; i < count; i++) {
          await tester.pump(const Duration(milliseconds: 80));
          await catalog.savePreview(
            tester,
            'motion/frame-${(frame++).toString().padLeft(3, '0')}',
          );
        }
      }

      await capture(8);
      await tester.tap(find.byKey(const ValueKey('replay-takeoff')));
      await capture(22);
      await tester.tap(find.byKey(const ValueKey('page-patterns')));
      await capture(10);
      await tester.tap(find.byKey(const ValueKey('page-dashboard')));
      await capture(22);
      expect(tester.takeException(), isNull);
    });
  }
}
