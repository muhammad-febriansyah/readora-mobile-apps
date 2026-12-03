import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../data/providers/api_exception.dart';
import '../../../routes/app_pages.dart';
import '../../interests/controllers/interests_controller.dart';

class RegisterController extends GetxController {
  RegisterController(this._auth);

  final AuthService _auth;

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final passwordConfirmation = TextEditingController();
  final isSubmitting = false.obs;

  /// Keyed by the field names of the API. They appear after the first try, then
  /// update while typing.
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
      await _auth.register(
        name: name.text.trim(),
        email: email.text.trim().toLowerCase(),
        password: password.text,
        passwordConfirmation: passwordConfirmation.text,
      );

      if (isClosed) {
        return;
      }

      TextInput.finishAutofillContext();
      AppToast.success('Akun berhasil dibuat'.tr);
      await Get.offAllNamed<void>(Routes.INTERESTS, arguments: InterestsOrigin.register);
    } on ApiException catch (error) {
      if (!isClosed) {
        _showError(error);
      }
    } finally {
      isSubmitting.value = false;
    }
  }

  void openLogin() => Get.previousRoute == Routes.LOGIN ? Get.back<void>() : Get.offNamed<void>(Routes.LOGIN);

  void _showError(ApiException error) {
    errors.assignAll(error.fieldErrors);

    if (errors.isEmpty) {
      AppToast.error('Gagal membuat akun'.tr, message: error.message);
    }
  }

  /// Only what is certain on the device. The server checks the rest, such as
  /// whether the password is strong enough or the email is taken.
  bool _validate() {
    errors.assignAll({
      'name': ?Validators.required(name.text, 'Nama'.tr),
      'email': ?Validators.email(email.text),
      'password': ?Validators.password(password.text, 'Kata sandi'.tr),
      'password_confirmation': ?Validators.confirmation(passwordConfirmation.text, password.text),
    });

    return errors.isEmpty;
  }

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    password.dispose();
    passwordConfirmation.dispose();
    super.onClose();
  }
}
