import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find(), AccountRepository(Get.find()), Get.find()));
  }
}
