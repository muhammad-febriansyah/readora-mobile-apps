import 'package:get/get.dart';

import '../../../data/repositories/annotation_repository.dart';
import '../../../data/repositories/library_repository.dart';
import '../../../data/repositories/reading_list_repository.dart';
import '../controllers/annotations_controller.dart';
import '../controllers/library_controller.dart';
import '../controllers/reading_lists_controller.dart';

class LibraryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LibraryController>(() => LibraryController(LibraryRepository(Get.find()), Get.find()));
    Get.lazyPut<ReadingListsController>(
      () => ReadingListsController(ReadingListRepository(Get.find()), Get.find()),
      fenix: true,
    );
    Get.lazyPut<AnnotationsController>(() => AnnotationsController(AnnotationRepository(Get.find())), fenix: true);
  }
}
