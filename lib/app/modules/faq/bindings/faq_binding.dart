import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/faq_controller.dart';

class FaqBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FaqController>(() => FaqController(AccountRepository(Get.find()), Get.find(), Get.find()));
  }
}
