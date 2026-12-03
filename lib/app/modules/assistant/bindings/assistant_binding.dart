import 'package:get/get.dart';

import '../../../data/repositories/assistant_repository.dart';
import '../../../data/repositories/library_repository.dart';
import '../controllers/assistant_controller.dart';

class AssistantBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AssistantController>(
      () => AssistantController(
        assistant: AssistantRepository(Get.find()),
        library: LibraryRepository(Get.find()),
        auth: Get.find(),
        language: Get.find(),
      ),
    );
  }
}
