import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/resend_timer.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/api_exception.dart';
import '../../../routes/app_pages.dart';

class ForgotPasswordController extends GetxController {
  ForgotPasswordController(this._auth, Object? email)
    : email = TextEditingController(text: email is String ? email : '');

  final AuthService _auth;

  /// Filled with what was typed on the login page.
  final TextEditingController email;
  final emailError = RxnString();
  final isSubmitting = false.obs;

  /// Where the link went. Null until the first one is sent.
  final sentTo = RxnString();
  final resendTimer = ResendTimer();

  bool _wasSubmitted = false;

  void validateOnChange(String _) {
    if (_wasSubmitted) {
      emailError.value = Validators.email(email.text);
    }
  }

  Future<void> submit() async {
    if (isSubmitting.value || resendTimer.isWaiting) {
      return;
    }

    _wasSubmitted = true;
    emailError.value = Validators.email(email.text);

    if (emailError.value != null) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isSubmitting.value = true;
    final address = email.text.trim().toLowerCase();
    final isResend = sentTo.value != null;

    try {
      await _auth.sendPasswordResetLink(address);

      if (isClosed) {
        return;
      }

      sentTo.value = address;
      resendTimer.start();

      if (isResend) {
        AppToast.success('Tautan dikirim ulang'.tr);
      }
    } on ApiException catch (error) {
      if (isClosed) {
        return;
      }

      emailError.value = error.fieldErrors['email'];

      if (emailError.value == null) {
        AppToast.error('Gagal mengirim tautan'.tr, message: error.message);
      }
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Back to the form, for example after a typo.
  void changeEmail() {
    resendTimer.reset();
    sentTo.value = null;
  }

  void openLogin() => Get.previousRoute == Routes.LOGIN ? Get.back<void>() : Get.offNamed<void>(Routes.LOGIN);

  @override
  void onClose() {
    resendTimer.dispose();
    email.dispose();
    super.onClose();
  }
}
