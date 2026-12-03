import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readora/app/core/services/auth_service.dart';
import 'package:readora/app/core/services/site_service.dart';
import 'package:readora/app/core/widgets/widgets.dart';
import 'package:readora/app/data/models/app_user.dart';
import 'package:readora/app/modules/login/views/login_view.dart';
import 'package:readora/app/routes/app_pages.dart';
import 'package:readora/main.dart';
import 'package:toastification/toastification.dart';

import 'helpers.dart';

void main() {
  late SiteService site;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    site = putServices(isSignedIn: false, respond: (_) => (200, {'data': {'name': 'Toko Buku Sinta'}}));
  });
  tearDown(() {
    toastification.managers.clear();
    Get.reset();
  });

  void testLogin(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(
      name,
      (tester) => withoutFontLoading(() async {
        await tester.pumpWidget(const ReadoraApp());
        await tester.pumpAndSettle();
        await body(tester);
      }),
    );
  }

  Finder field(int index) => find.descendant(of: find.byType(LoginView), matching: find.byType(TextField)).at(index);

  Future<void> showToast(WidgetTester tester) async {
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> closeToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testLogin('shows the site name from the API', (tester) async {
    expect(find.text('Readora'), findsOneWidget);

    await tester.runAsync(site.refreshSettings);
    await tester.pumpAndSettle();
    expect(find.text('Toko Buku Sinta'), findsOneWidget);
  });

  testLogin('shows an error under each empty field', (tester) async {
    await tester.tap(find.widgetWithText(AppButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Alamat email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testLogin('checks the email while typing only after the first try', (tester) async {
    await tester.enterText(field(0), 'bukan-email');
    await tester.pumpAndSettle();
    expect(find.text('Format email tidak valid.'), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Format email tidak valid.'), findsOneWidget);

    await tester.enterText(field(0), 'sinta@readora.test');
    await tester.pumpAndSettle();
    expect(find.text('Format email tidak valid.'), findsNothing);
  });

  testLogin('the Google button says that it is not available yet', (tester) async {
    await tester.ensureVisible(find.text('Lanjutkan dengan Google'));
    await tester.tap(find.text('Lanjutkan dengan Google'));
    await showToast(tester);

    expect(find.text('Login Google belum tersedia'), findsOneWidget);
    await closeToast(tester);
  });

  for (final (label, route) in [('Lupa kata sandi?', Routes.FORGOT_PASSWORD), ('Daftar', Routes.REGISTER)]) {
    testLogin('$label opens $route', (tester) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, route);
    });
  }

  testLogin('the password stays hidden and is not suggested by the keyboard', (tester) async {
    final password = tester.widget<TextField>(field(1));

    expect(password.obscureText, isTrue);
    expect(password.enableSuggestions, isFalse);
    expect(password.autofillHints, [AutofillHints.password]);
  });

  testLogin('every control has a label and a large enough target', (tester) async {
    final semantics = tester.ensureSemantics();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testLogin('guests start on the login page and cannot go back', (tester) async {
    expect(Get.currentRoute, Routes.LOGIN);
    expect(find.byType(BackButton), findsNothing);
  });

  for (final route in [Routes.MAIN, Routes.HOME, '/book-detail/contoh', Routes.ORDERS]) {
    testLogin('guests who open $route are sent to the login page', (tester) async {
      unawaited(Get.offAllNamed<void>(route));
      await tester.pumpAndSettle();

      expect(find.byType(LoginView), findsOneWidget);
      expect(Get.currentRoute, Routes.LOGIN);
    });
  }

  for (final route in [Routes.REGISTER, Routes.FAQ, '/static-page/privacy']) {
    testLogin('guests can open $route', (tester) async {
      unawaited(Get.toNamed<void>(route));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, route);
    });
  }

  for (final (name, size, scale) in [
    ('a small phone with large text', const Size(320, 568), 2.0),
    ('a phone in landscape', const Size(740, 360), 1.0),
    ('a tablet', const Size(1024, 1366), 1.0),
  ]) {
    testLogin('fits $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Daftar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testLogin('signing out returns to the login page', (tester) async {
    final auth = Get.find<AuthService>();
    auth.user.value = const AppUser(id: 1, name: 'Sinta', email: 'sinta@readora.test');
    unawaited(Get.offAllNamed<void>(Routes.MAIN));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.MAIN);

    await tester.runAsync(auth.logout);
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });
}
