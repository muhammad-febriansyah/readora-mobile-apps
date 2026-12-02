import 'package:get/get.dart';

import '../../../data/models/blog.dart';
import '../../../data/repositories/blog_repository.dart';
import '../controllers/blog_detail_controller.dart';

class BlogDetailBinding extends Bindings {
  @override
  void dependencies() {
    final slug = Get.parameters['slug'] ?? '';
    final post = Get.arguments;

    Get.lazyPut<BlogDetailController>(
      () => BlogDetailController(
        slug,
        BlogRepository(Get.find()),
        Get.find(),
        preview: post is BlogPost && post.slug == slug ? post : null,
      ),
    );
  }
}
