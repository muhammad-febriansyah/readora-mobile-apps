import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/providers/api_exception.dart';
import '../../../routes/app_pages.dart';
import '../../login/controllers/login_controller.dart';

class TwoFactorController extends GetxController {
  TwoFactorController(this._auth, Object? arguments) : _credentials = arguments is LoginCredentials ? arguments : null;

  final AuthService _auth;

  /// Null when the page is opened without signing in first.
  final LoginCredentials? _credentials;

  final code = TextEditingController();
  final codeError = RxnString();
  final usesRecoveryCode = false.obs;
  final isSubmitting = false.obs;

  void toggleRecoveryCode() {
    usesRecoveryCode.toggle();
    code.clear();
    codeError.value = null;
  }

  Future<void> submit() async {
    final credentials = _credentials;

    if (isSubmitting.value) {
      return;
    }

    if (credentials == null) {
      await Get.offAllNamed<void>(Routes.LOGIN);

      return;
    }

    final value = usesRecoveryCode.value ? code.text.trim() : code.text.replaceAll(RegExp(r'\s'), '');
    codeError.value = _validate(value);

    if (codeError.value != null) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    isSubmitting.value = true;

    try {
      final user = await _auth.login(
        email: credentials.email,
        password: credentials.password,
        code: usesRecoveryCode.value ? null : value,
        recoveryCode: usesRecoveryCode.value ? value : null,
      );

      if (isClosed) {
        return;
      }

      AppToast.success('Selamat datang'.tr, message: user.name);
      await Get.offAllNamed<void>(Routes.MAIN);
    } on ApiException catch (error) {
      if (isClosed) {
        return;
      }

      codeError.value = error.fieldErrors['code'] ?? error.fieldErrors['recovery_code'];

      // A wrong code cannot be corrected, only typed again.
      if (codeError.value != null) {
        code.clear();
      }

      if (codeError.value == null) {
        AppToast.error('Gagal masuk'.tr, message: error.message);
      }
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _validate(String value) {
    if (usesRecoveryCode.value) {
      return value.isEmpty ? 'Kode pemulihan wajib diisi.'.tr : null;
    }

    return RegExp(r'^\d{6}$').hasMatch(value) ? null : 'Masukkan 6 angka dari aplikasi autentikator.'.tr;
  }

  @override
  void onClose() {
    code.dispose();
    super.onClose();
  }
}
