import 'package:get/get.dart';

import '../../../data/models/payment_order.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../../../data/repositories/plan_repository.dart';
import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    final opening = Get.arguments;

    Get.lazyPut<CheckoutController>(
      () => CheckoutController(
        Get.parameters['plan'] ?? '',
        CheckoutRepository(Get.find()),
        PlanRepository(Get.find()),
        opening: opening is CheckoutOpening ? opening : null,
      ),
    );
  }
}
