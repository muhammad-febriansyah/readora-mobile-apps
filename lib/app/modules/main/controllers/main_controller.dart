import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/app_update_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/push_service.dart';

class MainController extends GetxController {
  /// Gives the home page a moment, so the location sheet does not open on top
  /// of another first-run sheet.
  static const _locationDelay = Duration(seconds: 2);

  @override
  void onReady() {
    super.onReady();
    unawaited(_offerSheets());
  }

  /// One sheet at a time: the update offer first, then the location question,
  /// then the notification permission.
  Future<void> _offerSheets() async {
    await Get.find<AppUpdateService>().offerUpdate();
    await Future<void>.delayed(_locationDelay);

    if (!isClosed) {
      await Get.find<LocationService>().maybeAsk();
    }

    if (!isClosed) {
      await Get.find<PushService>().onMainScreen();
    }
  }
}
