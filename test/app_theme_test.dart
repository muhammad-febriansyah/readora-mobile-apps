import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readora/app/core/theme/app_colors.dart';
import 'package:readora/app/core/utils/app_toast.dart';
import 'package:readora/app/modules/home/views/home_view.dart';
import 'package:readora/main.dart';
import 'package:toastification/toastification.dart';

/// Fonts cannot be downloaded in tests, so only errors about loading them are ignored.
Future<void> withoutFontLoading(Future<void> Function() body) {
  final done = Completer<void>();

  runZonedGuarded(
    () async {
      await body();
      done.complete();
    },
    (error, stack) {
      if (!error.toString().contains('allowRuntimeFetching') && !done.isCompleted) {
        done.completeError(error, stack);
      }
    },
  );

  return done.future;
}

Future<void> openApp(WidgetTester tester) async {
  await tester.pumpWidget(const ReadoraApp());
  await tester.pumpAndSettle();
}

BuildContext pageContext(WidgetTester tester) => tester.element(find.byType(Scaffold).first);

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);
  tearDown(() {
    toastification.managers.clear();
    Get.reset();
  });

  testWidgets('pages get the web palette and Poppins', (tester) async {
    await withoutFontLoading(() async {
      await openApp(tester);

      expect(find.byType(HomeView), findsOneWidget);
      final theme = Theme.of(pageContext(tester));
      expect(theme.colorScheme.primary, const Color(0xFF016040));
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF7F8FD));
      expect(theme.textTheme.bodyMedium!.fontFamily, startsWith('Poppins'));
      expect(theme.textTheme.bodyMedium!.color, AppColors.foreground);
      expect(theme.textTheme.headlineSmall!.fontFamily, 'Poppins_700');
      expect(theme.textTheme.labelLarge!.fontFamily, 'Poppins_600');
    });
  });

  test('white toast text stays readable on every toast color', () {
    for (final color in [AppColors.toastSuccess, AppColors.toastWarning, AppColors.toastError]) {
      final contrast = (AppColors.onToast.computeLuminance() + 0.05) / (color.computeLuminance() + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets(
    'text fields, dialogs, and the messenger work under GetMaterialApp',
    (tester) async {
      await withoutFontLoading(() async {
        await openApp(tester);
        final context = pageContext(tester);

        unawaited(showDialog<void>(context: context, builder: (_) => const AlertDialog(content: TextField())));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'halo');
        await tester.longPress(find.byType(TextField));
        await tester.pumpAndSettle();
        expect(find.text('halo'), findsOneWidget);
        expect(tester.takeException(), isNull);

        Navigator.of(context).pop();
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('pesan')));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('pesan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    },
    variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}),
  );

  for (final (name, show, background) in [
    ('success is green', AppToast.success, AppColors.toastSuccess),
    ('warning is orange', AppToast.warning, AppColors.toastWarning),
    ('error is red', AppToast.error, AppColors.toastError),
  ]) {
    testWidgets('toast: $name and closes by itself', (tester) async {
      await withoutFontLoading(() async {
        await openApp(tester);

        show('Judul', message: 'Pesan');
        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(tester.widget<Text>(find.text('Judul')).style!.color, AppColors.onToast);
        expect(tester.widget<Text>(find.text('Pesan')).style!.color, AppColors.onToast);
        final icon = tester.widget<Icon>(find.byType(Icon).first);
        expect(icon.color!.toARGB32(), AppColors.onToast.toARGB32());
        final surfaces = tester
            .widgetList<Container>(find.ancestor(of: find.text('Judul'), matching: find.byType(Container)))
            .map((container) => container.decoration)
            .whereType<BoxDecoration>();
        expect(surfaces.map((surface) => surface.color?.toARGB32()), contains(background.toARGB32()));
        expect(surfaces.map((surface) => surface.border?.top.style), everyElement(anyOf(isNull, BorderStyle.none)));

        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Judul'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
