import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;

import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/home_data.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../routes/app_links.dart';
import '../controllers/search_controller.dart';
import 'book_search_panel.dart';

/// The book search in a sheet over the current page. Closes when a book opens.
abstract final class BookSearchSheet {
  /// Each sheet gets its own controller, so closing one never removes the next one's.
  static int _opened = 0;

  static Future<void> show({List<BookItem> suggestions = const []}) async {
    final tag = 'book-search-sheet-${_opened++}';
    final controller = Get.put(SearchController(BookRepository(Get.find()), Get.find()), tag: tag);

    final book = await AppSheet.showTall<BookItem>(
      title: 'Cari buku'.tr,
      builder: (context) => BookSearchPanel(
        controller: controller,
        suggestions: suggestions,
        onOpen: (book) => Navigator.of(context).pop(book),
      ),
    );

    // The sheet is still drawn while it slides away.
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (Get.isRegistered<SearchController>(tag: tag)) {
        Get.delete<SearchController>(tag: tag);
      }
    });

    if (book != null) {
      await Get.toNamed<void>(AppLinks.bookDetail(book.slug), arguments: BookOpening(book: book));
    }
  }
}
