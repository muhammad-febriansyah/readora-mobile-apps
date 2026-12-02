import 'package:get/get.dart';

import '../../../data/models/payment_order.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../controllers/payment_status_controller.dart';

class PaymentStatusBinding extends Bindings {
  @override
  void dependencies() {
    final order = Get.arguments;

    Get.lazyPut<PaymentStatusController>(
      () => PaymentStatusController(
        int.tryParse(Get.parameters['id'] ?? '') ?? 0,
        CheckoutRepository(Get.find()),
        Get.find(),
        initial: order is PaymentOrder ? order : null,
      ),
    );
  }
}
