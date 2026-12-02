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
  static const _tag = 'book-search-sheet';

  static Future<void> show({List<BookItem> suggestions = const []}) async {
    final controller = Get.put(SearchController(BookRepository(Get.find()), Get.find()), tag: _tag);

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
      if (Get.isRegistered<SearchController>(tag: _tag) && Get.find<SearchController>(tag: _tag) == controller) {
        Get.delete<SearchController>(tag: _tag);
      }
    });

    if (book != null) {
      await Get.toNamed<void>(AppLinks.bookDetail(book.slug), arguments: BookOpening(book: book));
    }
  }
}
