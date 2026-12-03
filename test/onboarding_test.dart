import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readora/app/core/services/app_preferences.dart';
import 'package:readora/app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:readora/app/modules/onboarding/views/onboarding_view.dart';
import 'package:readora/app/routes/app_pages.dart';
import 'package:readora/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);
  tearDown(Get.reset);

  /// Starts the app as `main()` does, with what is stored on the device.
  Future<void> startApp(WidgetTester tester, {Map<String, Object> stored = const {}}) async {
    SharedPreferences.setMockInitialValues(stored);
    putServices(store: await SharedPreferences.getInstance());
    final preferences = Get.find<AppPreferences>();
    await tester.pumpWidget(
      app.ReadoraApp(initialRoute: preferences.isOnboardingDone ? AppPages.INITIAL : Routes.ONBOARDING),
    );
    await tester.pumpAndSettle();
  }

  Future<bool> isSaved() async => (await AppPreferences.load()).isOnboardingDone;

  void testApp(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(name, (tester) => withoutFontLoading(() => body(tester)));
  }

  testApp('the three steps lead to the home page and are remembered', (tester) async {
    await startApp(tester);

    for (final (index, step) in OnboardingController.steps.indexed) {
      expect(find.text(step.title), findsOneWidget);
      expect(find.bySemanticsLabel('Langkah ${index + 1} dari 3'), findsOneWidget);
      await tester.tap(find.text(index == 2 ? 'Mulai membaca' : 'Lanjut'));
      await tester.pumpAndSettle();
    }

    expect(Get.currentRoute, Routes.MAIN);
    expect(find.byType(OnboardingView), findsNothing);
    expect(await isSaved(), isTrue);
  });

  testApp('skipping goes home and is remembered', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.MAIN);
    expect(await isSaved(), isTrue);
  });

  testApp('readers who finished it start on the home page', (tester) async {
    await startApp(tester, stored: {'onboarding_done': true});

    expect(Get.currentRoute, Routes.MAIN);
    expect(find.byType(OnboardingView), findsNothing);
  });

  testApp('swiping changes the step and the last one cannot be skipped', (tester) async {
    await startApp(tester);

    for (var swipe = 0; swipe < 2; swipe++) {
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
    }

    expect(find.text('Mulai membaca'), findsOneWidget);
    expect(find.text('Lewati'), findsNothing);
  });

  testApp('the back button returns to the previous step without finishing', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(OnboardingController.steps.first.title), findsOneWidget);
    expect(Get.currentRoute, Routes.ONBOARDING);
    expect(await isSaved(), isFalse);
  });

  testApp('the app still opens when the device storage fails', (tester) async {
    putServices();
    expect(Get.find<AppPreferences>().isOnboardingDone, isFalse);
    await tester.pumpWidget(const app.ReadoraApp(initialRoute: Routes.ONBOARDING));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.MAIN);
  });

  for (final (name, size, scale) in [
    ('a small phone with large text', const Size(320, 568), 2.0),
    ('a phone in landscape', const Size(740, 360), 1.0),
    ('a tablet', const Size(1024, 1366), 1.0),
  ]) {
    testApp('every step fits $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await startApp(tester);

      for (var step = 0; step < 2; step++) {
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Lanjut'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
