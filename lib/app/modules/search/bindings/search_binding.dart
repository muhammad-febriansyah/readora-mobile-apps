import 'package:get/get.dart';

import '../../../data/repositories/book_repository.dart';
import '../controllers/search_controller.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SearchController>(() => SearchController(BookRepository(Get.find()), Get.find()));
  }
}
