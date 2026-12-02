import 'package:get/get.dart';

import '../../../data/models/book_detail.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/comment_repository.dart';
import '../controllers/book_detail_controller.dart';

class BookDetailBinding extends Bindings {
  @override
  void dependencies() {
    final slug = Get.parameters['slug'] ?? '';
    final opening = Get.arguments;

    // A book page can open another one, so each book has its own controller.
    Get.lazyPut<BookDetailController>(
      () => BookDetailController(
        slug: slug,
        opening: opening is BookOpening ? opening : null,
        books: BookRepository(Get.find()),
        comments: CommentRepository(Get.find()),
        auth: Get.find(),
        language: Get.find(),
      ),
      tag: slug,
    );
  }
}
