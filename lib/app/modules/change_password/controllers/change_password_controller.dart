import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/api_exception.dart';

class ChangePasswordController extends GetxController {
  ChangePasswordController(this._auth);

  final AuthService _auth;

  final currentPassword = TextEditingController();
  final password = TextEditingController();
  final passwordConfirmation = TextEditingController();
  final isSubmitting = false.obs;

  /// Keyed by the field names of the API.
  final errors = <String, String>{}.obs;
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

    try {
      await _auth.changePassword(
        currentPassword: currentPassword.text,
        password: password.text,
        passwordConfirmation: passwordConfirmation.text,
      );

      if (isClosed) {
        return;
      }

      TextInput.finishAutofillContext();
      AppToast.success('Kata sandi diubah'.tr, message: 'Perangkat lain sudah dikeluarkan dari akun kamu.'.tr);
      Get.back<void>();
    } on ApiException catch (error) {
      if (isClosed) {
        return;
      }

      errors.assignAll(error.fieldErrors);

      if (errors.isEmpty) {
        AppToast.error('Gagal mengubah kata sandi'.tr, message: error.message);
      }
    } finally {
      isSubmitting.value = false;
    }
  }

  bool _validate() {
    errors.assignAll({
      'current_password': ?Validators.password(currentPassword.text, 'Kata sandi saat ini'.tr, isNew: false),
      'password': ?Validators.password(password.text, 'Kata sandi baru'.tr),
      'password_confirmation': ?Validators.confirmation(passwordConfirmation.text, password.text),
    });

    return errors.isEmpty;
  }

  @override
  void onClose() {
    currentPassword.dispose();
    password.dispose();
    passwordConfirmation.dispose();
    super.onClose();
  }
}
