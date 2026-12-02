import 'package:get/get.dart';

import '../../../data/repositories/blog_repository.dart';
import '../controllers/blog_controller.dart';

class BlogBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BlogController>(() => BlogController(BlogRepository(Get.find())));
  }
}
