import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/app_update_service.dart';

class MainController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    unawaited(Get.find<AppUpdateService>().offerUpdate());
  }
}
