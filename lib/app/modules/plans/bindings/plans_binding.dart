import 'package:get/get.dart';

import '../../../data/models/membership_plan.dart';
import '../../../data/repositories/plan_repository.dart';
import '../controllers/plans_controller.dart';

class PlansBinding extends Bindings {
  @override
  void dependencies() {
    final opening = Get.arguments;

    Get.lazyPut<PlansController>(
      () => PlansController(
        PlanRepository(Get.find()),
        Get.find(),
        Get.find(),
        opening: opening is PlansOpening ? opening : null,
      ),
    );
  }
}
