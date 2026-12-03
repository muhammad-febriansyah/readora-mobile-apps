import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/app_preferences.dart';
import '../../../core/services/app_update_service.dart';
import '../../../routes/app_pages.dart';

/// Shows the logo for a moment, then opens the page the reader should see.
class SplashController extends GetxController {
  SplashController(this._preferences, this._update);

  static const _duration = Duration(seconds: 2);

  final AppPreferences _preferences;
  final AppUpdateService _update;
  Timer? _timer;

  @override
  void onReady() {
    super.onReady();
    _timer = Timer(_duration, _open);
  }

  /// `AuthGuard` sends readers without a session on to the login page.
  void _open() => Get.offAllNamed<void>(switch (_update.need) {
    UpdateNeed.required => Routes.FORCE_UPDATE,
    _ => _preferences.isOnboardingDone ? Routes.MAIN : Routes.ONBOARDING,
  });

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
