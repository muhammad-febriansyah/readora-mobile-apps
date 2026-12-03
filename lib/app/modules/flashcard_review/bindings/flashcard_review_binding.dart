import 'package:get/get.dart';

import '../../../data/repositories/annotation_repository.dart';
import '../controllers/flashcard_review_controller.dart';

class FlashcardReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FlashcardReviewController>(() => FlashcardReviewController(AnnotationRepository(Get.find())));
  }
}
