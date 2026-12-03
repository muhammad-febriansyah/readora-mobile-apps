import 'package:get/get.dart';

import '../../../data/repositories/interest_repository.dart';
import '../controllers/interests_controller.dart';

class InterestsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InterestsController>(() => InterestsController(InterestRepository(Get.find()), Get.arguments));
  }
}
