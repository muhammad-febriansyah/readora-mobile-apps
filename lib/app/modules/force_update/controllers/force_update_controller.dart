import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/app_update_service.dart';
import '../../../core/services/site_service.dart';
import '../../../routes/app_pages.dart';

/// Starts the update right away, and checks again whenever the reader comes back, for example from the store,
/// in case the admin lowered the minimum version.
class ForceUpdateController extends GetxController {
  ForceUpdateController(this.updates, this._site);

  final AppUpdateService updates;
  final SiteService _site;
  late final AppLifecycleListener _lifecycle;

  bool get isIos => Platform.isIOS;

  @override
  void onInit() {
    super.onInit();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_recheck()));
    unawaited(_recheck());
  }

  /// Google Play's update screen opens by itself once; the store only opens
  /// from the button.
  @override
  void onReady() {
    super.onReady();
    unawaited(updates.updateThroughPlay());
  }

  @override
  void onClose() {
    _lifecycle.dispose();
    super.onClose();
  }

  Future<void> _recheck() async {
    await _site.refreshSettings();

    if (!isClosed && updates.need != UpdateNeed.required) {
      await Get.offAllNamed<void>(Routes.SPLASH);
    }
  }
}
