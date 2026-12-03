import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart' show GoogleSignInException;

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/api_exception.dart';
import '../../../routes/app_pages.dart';

/// Handed to the two-factor page. Kept in memory only.
typedef LoginCredentials = ({String email, String password});

class LoginController extends GetxController {
  LoginController(this._auth);

  final AuthService _auth;

  final email = TextEditingController();
  final password = TextEditingController();
  final isSubmitting = false.obs;

  /// Errors appear after the first try, then update while typing.
  final emailError = RxnString();
  final passwordError = RxnString();
  bool _wasSubmitted = false;

  void validateOnChange(String _) {
    if (_wasSubmitted) {
      _validate();
    }
  }

  Future<void> submit() async {
    if (isSubmitting.value) {
      return;
    }

    _wasSubmitted = true;

    if (!_validate()) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isSubmitting.value = true;
    final LoginCredentials credentials = (email: email.text.trim(), password: password.text);

    try {
      final user = await _auth.login(email: credentials.email, password: credentials.password);

      if (isClosed) {
        return;
      }

      TextInput.finishAutofillContext();
      AppToast.success('Selamat datang'.tr, message: user.name);
      await Get.offAllNamed<void>(Routes.MAIN);
    } on ApiException catch (error) {
      if (!isClosed) {
        _showError(error, credentials);
      }
    } finally {
      isSubmitting.value = false;
    }
  }

  final isSigningInWithGoogle = false.obs;

  Future<void> signInWithGoogle() async {
    if (!_auth.canUseGoogle) {
      AppToast.warning('Login Google belum tersedia'.tr, message: 'Gunakan email dan kata sandi dulu.'.tr);

      return;
    }

    if (isSubmitting.value || isSigningInWithGoogle.value) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isSigningInWithGoogle.value = true;

    try {
      final user = await _auth.loginWithGoogle();

      if (user == null || isClosed) {
        return;
      }

      AppToast.success('Selamat datang'.tr, message: user.name);
      await Get.offAllNamed<void>(Routes.MAIN);
    } on ApiException catch (error) {
      if (isClosed) {
        return;
      }

      if (error.code == 'signed_in_elsewhere') {
        unawaited(_showSignedInElsewhere(error.message));
      } else {
        AppToast.error('Gagal masuk dengan Google'.tr, message: error.message);
      }
    } on GoogleSignInException catch (_) {
      if (!isClosed) {
        AppToast.error('Gagal masuk dengan Google'.tr, message: 'Coba lagi, atau masuk dengan email.'.tr);
      }
    } finally {
      isSigningInWithGoogle.value = false;
    }
  }

  void openForgotPassword() => Get.toNamed<void>(Routes.FORGOT_PASSWORD, arguments: email.text.trim());

  void openRegister() => Get.toNamed<void>(Routes.REGISTER);

  void _showError(ApiException error, LoginCredentials credentials) {
    if (error.code == 'signed_in_elsewhere') {
      _showSignedInElsewhere(error.message);

      return;
    }

    // The password was right and the account also asks for a code.
    if (error.fieldErrors.containsKey('code')) {
      Get.toNamed<void>(Routes.TWO_FACTOR, arguments: credentials);

      return;
    }

    emailError.value = error.fieldErrors['email'];
    passwordError.value = error.fieldErrors['password'];

    if (emailError.value == null && passwordError.value == null) {
      AppToast.error('Gagal masuk'.tr, message: error.message);
    }
  }

  /// One device per account. Resetting the password signs every device out.
  Future<void> _showSignedInElsewhere(String message) async {
    final wantsReset = await AppDialog.confirm(
      title: 'Akun sedang dipakai'.tr,
      message: message,
      confirmLabel: 'Atur ulang kata sandi'.tr,
      cancelLabel: 'Tutup'.tr,
    );

    if (wantsReset && !isClosed) {
      openForgotPassword();
    }
  }

  bool _validate() {
    emailError.value = Validators.email(email.text);
    passwordError.value = Validators.password(password.text, 'Kata sandi'.tr, isNew: false);

    return emailError.value == null && passwordError.value == null;
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }
}
