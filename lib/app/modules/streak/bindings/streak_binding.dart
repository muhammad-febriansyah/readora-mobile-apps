import 'package:get/get.dart';

import '../../../data/repositories/activity_repository.dart';
import '../controllers/streak_controller.dart';

class StreakBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StreakController>(() => StreakController(ActivityRepository(Get.find()), Get.find()));
  }
}
