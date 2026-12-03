import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditProfileController>(() => EditProfileController(Get.find(), AccountRepository(Get.find())));
  }
}
