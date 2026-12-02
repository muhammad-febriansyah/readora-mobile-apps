import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/delete_account_controller.dart';

class DeleteAccountBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeleteAccountController>(() => DeleteAccountController(Get.find(), AccountRepository(Get.find())));
  }
}
