import 'package:get/get.dart';

import '../../../data/repositories/annotation_repository.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/reading_repository.dart';
import '../controllers/reader_controller.dart';

class ReaderBinding extends Bindings {
  @override
  void dependencies() {
    final slug = Get.parameters['slug'] ?? '';
    final summaryId = int.tryParse(Get.parameters['summaryId'] ?? '') ?? 0;
    final opening = Get.arguments;

    // The next book opens over this one, so each summary has its own controller.
    Get.lazyPut<ReaderController>(
      () => ReaderController(
        slug: slug,
        summaryId: summaryId,
        startChapterId: opening is ReaderOpening ? opening.chapterId : null,
        reading: ReadingRepository(Get.find()),
        books: BookRepository(Get.find()),
        playback: Get.find(),
        tracker: Get.find(),
        settings: Get.find(),
        language: Get.find(),
        annotations: AnnotationRepository(Get.find()),
      ),
      tag: ReaderController.tagOf(slug, summaryId),
    );
  }
}
