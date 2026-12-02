import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/static_page_controller.dart';

class StaticPageBinding extends Bindings {
  @override
  void dependencies() {
    final slug = Get.parameters['slug'] ?? '';

    Get.lazyPut<StaticPageController>(() => StaticPageController(slug, AccountRepository(Get.find()), Get.find()));
  }
}
