import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readora/app/core/theme/app_colors.dart';
import 'package:readora/app/core/theme/app_insets.dart';
import 'package:readora/app/core/theme/app_radius.dart';
import 'package:readora/app/core/widgets/widgets.dart';
import 'package:readora/app/modules/home/views/home_view.dart';
import 'package:readora/main.dart';

import 'helpers.dart';

/// Shows [child] on a page of the real app, with its theme and navigator.
Future<void> pumpOnPage(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(const ReadoraApp());
  await tester.pumpAndSettle();
  unawaited(
    Navigator.of(Get.context!).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

BoxDecoration controlDecoration(WidgetTester tester) =>
    tester
            .widget<AnimatedContainer>(
              find.descendant(of: find.byType(AppControlBox), matching: find.byType(AnimatedContainer)),
            )
            .decoration!
        as BoxDecoration;

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    putServices();
  });
  tearDown(Get.reset);

  void testOnPage(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(name, (tester) => withoutFontLoading(() => body(tester)));
  }

  group('AppButton', () {
    testOnPage('is a pill and calls onPressed', (tester) async {
      var taps = 0;
      await pumpOnPage(tester, AppButton(label: 'Simpan', onPressed: () => taps++));

      final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
      expect(style.shape!.resolve({}), isA<StadiumBorder>());
      expect(style.backgroundColor!.resolve({}), AppColors.primary);
      await tester.tap(find.text('Simpan'));
      expect(taps, 1);
    });

    testOnPage('ignores taps while loading or disabled', (tester) async {
      var taps = 0;
      await pumpOnPage(
        tester,
        Column(
          children: [
            AppButton(label: 'Memuat', isLoading: true, onPressed: () => taps++),
            const AppButton(label: 'Mati', onPressed: null),
          ],
        ).withoutAnimation(),
      );

      await tester.tap(find.text('Memuat'));
      await tester.tap(find.text('Mati'));
      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testOnPage('keeps a 48px touch target and does not overflow with a long label', (tester) async {
      await pumpOnPage(
        tester,
        SizedBox(
          width: 120,
          child: AppButton(label: 'Label yang sangat panjang sekali', icon: Iconsax.book, onPressed: () {}),
        ),
      );

      expect(tester.getSize(find.byType(AppButton)).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  });

  group('AppCard', () {
    testOnPage('is white with radius 16 and no shadow', (tester) async {
      await pumpOnPage(tester, const AppCard(child: Text('Isi')));

      final material = tester.widget<Material>(
        find.descendant(of: find.byType(AppCard), matching: find.byType(Material)),
      );
      expect(material.color, AppColors.card);
      expect(material.borderRadius, BorderRadius.circular(16));
      expect(material.elevation, 0);
    });

    testOnPage('shows the primary ring only while pressed', (tester) async {
      var taps = 0;
      await pumpOnPage(tester, AppCard(onTap: () => taps++, child: const Text('Isi')));
      Color ring() =>
          ((tester
                          .widget<AnimatedContainer>(
                            find.descendant(of: find.byType(AppCard), matching: find.byType(AnimatedContainer)),
                          )
                          .foregroundDecoration!
                      as BoxDecoration)
                  .border!
              .top
              .color);

      expect(ring().a, 0);
      final gesture = await tester.startGesture(tester.getCenter(find.text('Isi')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(ring(), AppColors.primary);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(ring().a, 0);
      expect(taps, 1);
    });
  });

  group('AppTextField', () {
    testOnPage('is a pill and shows the focus ring', (tester) async {
      await pumpOnPage(tester, const AppTextField(label: 'Email', hint: 'nama@email.com'));

      expect(controlDecoration(tester).borderRadius, BorderRadius.circular(AppRadius.full));
      expect(controlDecoration(tester).border!.top.color, AppColors.border);

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(controlDecoration(tester).border!.top.color, AppColors.primary);
      expect(controlDecoration(tester).boxShadow!.single.spreadRadius, 3);
      expect(tester.getSize(find.byType(AppControlBox)).height, greaterThanOrEqualTo(48));
    });

    testOnPage('has no border or shadow when filled, but still shows focus and errors', (tester) async {
      await pumpOnPage(tester, const AppTextField(label: 'Email', isFilled: true));
      expect(controlDecoration(tester).color, AppColors.background);
      expect(controlDecoration(tester).border!.top.color.a, 0);
      expect(controlDecoration(tester).boxShadow, isNull);

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(controlDecoration(tester).border!.top.color, AppColors.primary);

      await pumpOnPage(tester, const AppTextField(label: 'Email', isFilled: true, errorText: 'Salah.'));
      expect(controlDecoration(tester).border!.top.color, AppColors.destructive);
    });

    testOnPage('uses radius 16 for several lines', (tester) async {
      await pumpOnPage(tester, const AppTextField(label: 'Catatan', maxLines: 4));

      expect(controlDecoration(tester).borderRadius, BorderRadius.circular(16));
    });

    testOnPage('validates in a form, follows its controller, and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController(text: 'awal');
      addTearDown(controller.dispose);
      await pumpOnPage(
        tester,
        Form(
          key: formKey,
          child: AppTextField(
            controller: controller,
            label: 'Nama',
            isRequired: true,
            validator: (value) => value!.isEmpty ? 'Nama wajib diisi.' : null,
          ),
        ),
      );

      controller.clear();
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(controlDecoration(tester).border!.top.color, AppColors.destructive);

      controller.text = 'Sinta';
      expect(formKey.currentState!.validate(), isTrue);

      formKey.currentState!.reset();
      await tester.pump();
      expect(controller.text, 'awal');
    });

    testOnPage('shows and clears an error from the API', (tester) async {
      String? error = 'Email sudah dipakai.';
      late StateSetter update;
      await pumpOnPage(
        tester,
        StatefulBuilder(
          builder: (_, setState) {
            update = setState;
            return AppTextField(label: 'Email', errorText: error);
          },
        ),
      );
      expect(find.text('Email sudah dipakai.'), findsOneWidget);

      update(() => error = null);
      await tester.pump();
      expect(find.text('Email sudah dipakai.'), findsNothing);
    });

    testOnPage('hides a password until the reader shows it', (tester) async {
      await pumpOnPage(tester, const AppTextField(label: 'Kata sandi', isPassword: true));
      bool isObscured() => tester.widget<TextField>(find.byType(TextField)).obscureText;

      expect(isObscured(), isTrue);
      await tester.tap(find.byTooltip('Tampilkan kata sandi'));
      await tester.pump();
      expect(isObscured(), isFalse);
    });

    testOnPage('survives a replaced controller', (tester) async {
      final first = TextEditingController(text: 'satu');
      final second = TextEditingController(text: 'dua');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      var controller = first;
      late StateSetter update;
      await pumpOnPage(
        tester,
        StatefulBuilder(
          builder: (_, setState) {
            update = setState;
            return AppTextField(controller: controller);
          },
        ),
      );

      update(() => controller = second);
      await tester.pump();
      expect(find.text('dua'), findsOneWidget);
      first.text = 'lama';
      await tester.pump();
      expect(find.text('dua'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testOnPage('AppSelect picks an option from the sheet and keeps it when dismissed', (tester) async {
    String? value;
    await pumpOnPage(
      tester,
      StatefulBuilder(
        builder: (_, setState) => AppSelect<String>(
          label: 'Bahasa',
          value: value,
          options: const [
            AppOption(value: 'id', label: 'Indonesia'),
            AppOption(value: 'ms', label: 'Melayu'),
          ],
          onChanged: (selected) => setState(() => value = selected),
        ),
      ),
    );

    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Melayu'));
    await tester.pumpAndSettle();
    expect(value, 'ms');
    expect(find.text('Melayu'), findsOneWidget);

    await tester.tap(find.text('Melayu'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(value, 'ms');
  });

  testOnPage('checkbox and switch toggle from their label', (tester) async {
    var isChecked = false;
    var isOn = true;
    await pumpOnPage(
      tester,
      Column(
        children: [
          AppCheckbox(value: isChecked, label: 'Setuju', onChanged: (value) => isChecked = value),
          AppSwitch(value: isOn, label: 'Notifikasi', onChanged: (value) => isOn = value),
        ],
      ),
    );

    await tester.tap(find.text('Setuju'));
    await tester.tap(find.text('Notifikasi'));
    expect(isChecked, isTrue);
    expect(isOn, isFalse);
  });

  testOnPage('tabs and chips report what was tapped', (tester) async {
    var tab = 0;
    var chipTaps = 0;
    await pumpOnPage(
      tester,
      Column(
        children: [
          AppTabs(labels: const ['Tersimpan', 'Selesai'], selectedIndex: 0, onChanged: (index) => tab = index),
          AppChip(label: 'Bisnis', isSelected: false, onTap: () => chipTaps++),
        ],
      ),
    );

    await tester.tap(find.text('Selesai'));
    await tester.tap(find.text('Bisnis'));
    expect(tab, 1);
    expect(chipTaps, 1);
  });

  for (final (name, action, expected) in [
    ('confirmed', 'Hapus', true),
    ('cancelled', 'Batal', false),
    ('dismissed', null, false),
  ]) {
    testOnPage('AppDialog.confirm opens without a context and returns $expected when $name', (tester) async {
      await pumpOnPage(tester, const SizedBox());
      final result = AppDialog.confirm(
        title: 'Hapus akun?',
        message: 'Tidak bisa dibatalkan.',
        confirmLabel: 'Hapus',
        isDestructive: true,
      );
      await tester.pumpAndSettle();

      if (action == null) {
        await tester.tapAt(const Offset(5, 5));
      } else {
        await tester.tap(find.text(action));
      }
      await tester.pumpAndSettle();

      expect(await result, expected);
    });
  }

  group('AppBottomNav', () {
    const items = [
      AppNavItem(label: 'Beranda', icon: Iconsax.home, activeIcon: Iconsax.home5),
      AppNavItem(label: 'Libbi', icon: Iconsax.magic_star, activeIcon: Iconsax.magic_star5),
      AppNavItem(label: 'Profil', icon: Iconsax.profile_circle, activeIcon: Iconsax.profile_circle5),
    ];

    testOnPage('marks the selected item, reports taps, and has large labeled targets', (tester) async {
      final semantics = tester.ensureSemantics();
      final taps = <int>[];
      await pumpOnPage(tester, AppBottomNav(items: items, selectedIndex: 0, onSelected: taps.add));

      expect(tester.widget<Text>(find.text('Beranda')).style!.color, AppColors.primary);
      expect(tester.widget<Text>(find.text('Profil')).style!.color, AppColors.mutedForeground);
      expect(tester.getSemantics(find.bySemanticsLabel('Beranda')), isSemantics(isSelected: true, isButton: true));

      for (final label in ['Profil', 'Libbi', 'Beranda']) {
        await tester.tap(find.bySemanticsLabel(label));
      }
      expect(taps, [2, 1, 0]);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testOnPage('fits a small phone with large text', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpOnPage(tester, AppBottomNav(items: items, selectedIndex: 1, onSelected: (_) {}));
      expect(tester.takeException(), isNull);
    });

    testOnPage('floats over the page, and page insets let the last item clear it', (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 102);
      tester.view.viewPadding = const FakeViewPadding(bottom: 102);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ReadoraApp());
      await tester.pumpAndSettle();

      final body = tester.element(find.descendant(of: find.byType(HomeView), matching: find.byType(SizedBox)).last);
      final nav = tester.getRect(
        find.descendant(of: find.byType(AppBottomNav), matching: find.byType(Container)).first,
      );
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;

      expect(nav.height, AppBottomNav.height);
      expect(nav.left, greaterThan(0));
      expect(screen.height - nav.bottom, greaterThanOrEqualTo(34));
      expect(AppInsets.page(body).bottom, greaterThanOrEqualTo(screen.height - nav.top));
    });
  });

  testOnPage('every widget fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpOnPage(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(label: 'Mulai membaca', icon: Iconsax.book, onPressed: () {}),
          const AppStatCard(icon: Iconsax.flash_1, label: 'Streak', value: '12 hari', detail: 'Terpanjang 30 hari'),
          const AppTextField(label: 'Email', isRequired: true, errorText: 'Email wajib diisi.', prefixIcon: Iconsax.sms),
          AppSelect<String>(options: const [], value: null, onChanged: (_) {}, label: 'Bahasa'),
          AppCheckbox(value: true, label: 'Saya setuju dengan syarat', onChanged: (_) {}),
          AppSwitch(value: true, label: 'Papan peringkat', description: 'Tampilkan nama saya', onChanged: (_) {}),
          AppTabs(labels: const ['Tersimpan', 'Lanjut baca', 'Selesai'], selectedIndex: 0, onChanged: (_) {}),
          const Wrap(children: [AppBadge(label: 'Premium'), AppBadge(label: 'Gratis', icon: Iconsax.book)]),
          AppChip(label: 'Psikologi', isSelected: true, onTap: () {}),
          const AppAlert(title: 'Gagal memuat', description: 'Coba lagi nanti.', isDestructive: true),
          const AppEmptyState(icon: Iconsax.book, title: 'Belum ada buku', description: 'Simpan buku dulu.'),
          const AppAvatar(name: 'Sinta'),
          const AppSkeleton(height: 20),
        ],
      ).withoutAnimation(),
    );

    expect(tester.takeException(), isNull);
  });

  testOnPage('controls meet the Android tap target and label guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpOnPage(
      tester,
      Column(
        children: [
          AppButton(label: 'Simpan', onPressed: () {}),
          AppIconButton(icon: Iconsax.trash, tooltip: 'Hapus', onPressed: () {}),
          const AppTextField(label: 'Email'),
          AppCheckbox(value: true, label: 'Setuju', onChanged: (_) {}),
          AppSwitch(value: true, label: 'Notifikasi', onChanged: (_) {}),
        ],
      ),
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  test('badge text is readable on every variant', () {
    for (final variant in AppBadgeVariant.values.where((variant) => variant != AppBadgeVariant.outline)) {
      final light = variant.background.computeLuminance();
      final dark = variant.foreground.computeLuminance();
      final contrast = light > dark ? (light + 0.05) / (dark + 0.05) : (dark + 0.05) / (light + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5), reason: variant.name);
    }
  });
}

extension on Widget {
  /// Loops such as the skeleton would keep `pumpAndSettle` waiting forever.
  Widget withoutAnimation() => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: TickerMode(enabled: false, child: this),
    ),
  );
}
