import 'package:get/get.dart';

import '../controllers/reading_plan_detail_controller.dart';

class ReadingPlanDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReadingPlanDetailController>(() => ReadingPlanDetailController());
  }
}
