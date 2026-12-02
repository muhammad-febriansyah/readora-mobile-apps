import 'package:get/get.dart';

import '../../../data/models/home_data.dart';
import '../../../data/repositories/ai_token_repository.dart';
import '../../../data/repositories/deep_dive_repository.dart';
import '../controllers/deep_dive_controller.dart';

class DeepDiveBinding extends Bindings {
  @override
  void dependencies() {
    final book = Get.arguments;

    Get.lazyPut<DeepDiveController>(
      () => DeepDiveController(
        Get.parameters['slug'] ?? '',
        DeepDiveRepository(Get.find()),
        AiTokenRepository(Get.find()),
        Get.find(),
        Get.find(),
        book: book is BookItem ? book : null,
      ),
    );
  }
}
