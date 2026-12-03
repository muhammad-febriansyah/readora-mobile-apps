import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';
import '../views/account_deleted_view.dart';

class DeleteAccountController extends GetxController {
  DeleteAccountController(this._auth, this._account);

  final AuthService _auth;
  final AccountRepository _account;

  final password = TextEditingController();
  final passwordError = RxnString();
  final isSubmitting = false.obs;

  /// What the reader would lose. Null until it loads, and stays null offline.
  final overview = Rxn<AccountOverview>();

  String get firstName => (_auth.user.value?.name ?? '').trim().split(RegExp(r'\s+')).first;

  @override
  void onInit() {
    super.onInit();
    _loadOverview();
  }

  Future<void> _loadOverview() async {
    try {
      final loaded = await _account.overview();

      if (!isClosed) {
        overview.value = loaded;
      }
    } on ApiException catch (_) {
      // The page works without the numbers.
    }
  }

  void stay() => Get.back<void>();

  Future<void> submit() async {
    if (isSubmitting.value) {
      return;
    }

    if (password.text.isEmpty) {
      passwordError.value = 'Kata sandi wajib diisi.'.tr;

      return;
    }

    passwordError.value = null;
    FocusManager.instance.primaryFocus?.unfocus();
    isSubmitting.value = true;

    try {
      await _auth.deleteAccount(password.text);
      await Get.offAll<void>(() => const AccountDeletedView(), routeName: '/account-deleted');
    } on ApiException catch (error) {
      if (isClosed) {
        return;
      }

      passwordError.value = error.fieldErrors['password'];

      if (passwordError.value == null) {
        AppToast.error('Gagal menghapus akun'.tr, message: error.message);
      }
    } finally {
      if (!isClosed) {
        isSubmitting.value = false;
      }
    }
  }

  @override
  void onClose() {
    password.dispose();
    super.onClose();
  }
}
