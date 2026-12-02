import 'package:get/get.dart';

import '../../../data/repositories/catalog_repository.dart';
import '../controllers/explore_controller.dart';

class ExploreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExploreController>(() => ExploreController(CatalogRepository(Get.find()), Get.find()));
  }
}
