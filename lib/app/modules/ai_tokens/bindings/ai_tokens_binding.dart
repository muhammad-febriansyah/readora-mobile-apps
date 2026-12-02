import 'package:get/get.dart';

import '../../../data/repositories/ai_token_repository.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../controllers/ai_tokens_controller.dart';

class AiTokensBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AiTokensController>(
      () => AiTokensController(AiTokenRepository(Get.find()), CheckoutRepository(Get.find()), Get.find()),
    );
  }
}
