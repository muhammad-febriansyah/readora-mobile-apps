import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/resend_timer.dart';
import '../../../data/providers/api_exception.dart';
import '../../../routes/app_pages.dart';

/// The link opens in the browser, so the app checks again whenever the reader
/// comes back to it.
class VerifyEmailController extends GetxController with WidgetsBindingObserver {
  VerifyEmailController(this._auth);

  final AuthService _auth;

  final resendTimer = ResendTimer();
  final isChecking = false.obs;
  final isSending = false.obs;

  String get email => _auth.user.value?.email ?? '';

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      check(isAutomatic: true);
    }
  }

  Future<void> check({bool isAutomatic = false}) async {
    if (isChecking.value) {
      return;
    }

    isChecking.value = true;

    try {
      await _auth.reloadUser();

      if (isClosed) {
        return;
      }

      if (_auth.user.value?.isEmailVerified ?? false) {
        AppToast.success('Email terverifikasi'.tr);
        await Get.offAllNamed<void>(Routes.MAIN);
      } else if (!isAutomatic) {
        AppToast.warning('Email belum diverifikasi'.tr, message: 'Buka tautan di email kamu dulu.'.tr);
      }
    } on ApiException catch (error) {
      if (!isClosed && !isAutomatic) {
        AppToast.error('Gagal memeriksa'.tr, message: error.message);
      }
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> resend() async {
    if (isSending.value || resendTimer.isWaiting) {
      return;
    }

    isSending.value = true;

    try {
      await _auth.resendVerificationEmail();

      if (!isClosed) {
        resendTimer.start();
        AppToast.success('Tautan dikirim ulang'.tr);
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        AppToast.error('Gagal mengirim tautan'.tr, message: error.message);
      }
    } finally {
      isSending.value = false;
    }
  }

  void skip() => Get.offAllNamed<void>(Routes.MAIN);

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    resendTimer.dispose();
    super.onClose();
  }
}
