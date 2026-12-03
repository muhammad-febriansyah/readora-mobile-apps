import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readora/app/core/widgets/app_bottom_nav.dart';
import 'package:readora/app/modules/book_detail/views/book_detail_view.dart';
import 'package:readora/app/modules/reader/views/reader_view.dart';
import 'package:readora/app/routes/app_links.dart';
import 'package:readora/app/routes/app_pages.dart';
import 'package:readora/main.dart';

import 'helpers.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    putServices();
  });
  tearDown(Get.reset);

  for (final route in AppPages.routes.where((route) => route.name != Routes.MAIN)) {
    testWidgets('${route.name} opens its own page and can go back', (tester) async {
      await withoutFontLoading(() async {
        await tester.pumpWidget(const ReadoraApp());
        await tester.pumpAndSettle();

        unawaited(Get.toNamed<void>(route.name.replaceAllMapped(RegExp(r':\w+'), (_) => '7')));
        await tester.pumpAndSettle();

        expect(find.byType(route.page().runtimeType), findsOneWidget);
        expect(tester.takeException(), isNull);

        Get.back<void>();
        await tester.pumpAndSettle();
        expect(Get.currentRoute, Routes.MAIN);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('the app starts on the tabs and every tab opens', (tester) async {
    await withoutFontLoading(() async {
      await tester.pumpWidget(const ReadoraApp());
      await tester.pumpAndSettle();

      for (final title in ['Jelajah', 'Koleksi', 'Libbi', 'Profil', 'Beranda']) {
        await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.bySemanticsLabel(title)));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
        for (final icon in tester.widgetList<Icon>(find.byType(Icon))) {
          // Combining marks are drawn off-center.
          expect(String.fromCharCode(icon.icon!.codePoint), isNot(matches(RegExp(r'\p{M}', unicode: true))));
        }
        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets('links carry their parameters to the page', (tester) async {
    await withoutFontLoading(() async {
      await tester.pumpWidget(const ReadoraApp());
      await tester.pumpAndSettle();

      unawaited(Get.toNamed<void>(AppLinks.bookDetail('contoh-taman-pagi')));
      await tester.pumpAndSettle();
      expect(find.byType(BookDetailView), findsOneWidget);
      expect(Get.parameters['slug'], 'contoh-taman-pagi');

      unawaited(Get.toNamed<void>(AppLinks.reader(slug: 'contoh-taman-pagi', summaryId: 12)));
      await tester.pumpAndSettle();
      expect(find.byType(ReaderView), findsOneWidget);
      expect(Get.parameters['slug'], 'contoh-taman-pagi');
      expect(Get.parameters['summaryId'], '12');
    });
  });
}
