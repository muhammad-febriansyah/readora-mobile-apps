import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;

import '../../../core/theme/app_colors.dart';
import '../../../data/models/book_detail.dart';
import '../../../routes/app_links.dart';
import '../controllers/search_controller.dart';
import 'book_search_panel.dart';

class SearchView extends GetView<SearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.card,
      appBar: AppBar(backgroundColor: AppColors.card, surfaceTintColor: AppColors.card, title: Text('Cari buku'.tr)),
      // The list makes room for the keyboard itself.
      resizeToAvoidBottomInset: false,
      body: BookSearchPanel(
        controller: controller,
        onOpen: (book) => Get.toNamed<void>(AppLinks.bookDetail(book.slug), arguments: BookOpening(book: book)),
      ),
    );
  }
}
