import 'package:get/get.dart';

import '../../../data/repositories/affiliate_repository.dart';
import '../controllers/affiliate_controller.dart';

class AffiliateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AffiliateController>(() => AffiliateController(AffiliateRepository(Get.find()), Get.find()));
  }
}
