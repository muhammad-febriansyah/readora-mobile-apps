import 'package:get/get.dart';

import '../../../data/repositories/account_repository.dart';
import '../controllers/seats_controller.dart';

class SeatsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SeatsController>(() => SeatsController(AccountRepository(Get.find()), Get.find()));
  }
}
