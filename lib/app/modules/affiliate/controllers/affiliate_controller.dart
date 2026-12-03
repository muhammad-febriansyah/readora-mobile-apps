import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/affiliate.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/affiliate_repository.dart';
import '../../../routes/app_pages.dart';

class AffiliateController extends GetxController {
  AffiliateController(this.repository, this.auth);

  final AffiliateRepository repository;
  final AuthService auth;

  /// Null before the reader has applied.
  final account = Rxn<AffiliateAccount>();
  final isLoaded = false.obs;
  final error = RxnString();
  final acceptsRules = false.obs;
  final isApplying = false.obs;

  bool get isEmailVerified => auth.user.value?.isEmailVerified ?? false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && !isLoaded.value) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final message = await _fetch();

    if (message != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetch() async {
    try {
      final loaded = await repository.account();

      if (!isClosed) {
        account.value = loaded;
        isLoaded.value = true;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed ? null : exception.message;
    }
  }

  Future<void> apply() async {
    if (!acceptsRules.value || isApplying.value) {
      return;
    }

    isApplying.value = true;

    try {
      account.value = await repository.apply();
      AppToast.success('Pendaftaran terkirim'.tr, message: 'Admin akan memeriksanya.'.tr);
    } on ApiException catch (exception) {
      AppToast.error('Pendaftaran gagal'.tr, message: exception.fieldErrors['accept_terms'] ?? exception.message);
    } finally {
      if (!isClosed) {
        isApplying.value = false;
      }
    }
  }

  Future<void> openVerifyEmail() async {
    await Get.toNamed<void>(Routes.VERIFY_EMAIL);
    await auth.refreshUser();
  }

  Future<void> copyCode() async {
    final code = account.value?.code;

    if (code != null) {
      await Clipboard.setData(ClipboardData(text: code));
      AppToast.success('Kode disalin'.tr);
    }
  }

  /// Says plainly that the reader earns from the code, as the rules ask.
  Future<void> shareCode() async {
    final code = account.value?.code;

    if (code == null) {
      return;
    }

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Aku baca ringkasan buku di Readora. Kalau mau ikut, pakai kodeku @code saat membeli paket. Aku dapat komisi dari kode ini.'
              .trParams({'code': code}),
          sharePositionOrigin: Rect.fromLTWH(Get.width / 2, Get.height / 2, 1, 1),
        ),
      );
    } on PlatformException catch (_) {
      await copyCode();
    }
  }

  /// The message for each field the server refused, or null when it worked.
  Future<Map<String, String>?> withdraw({
    required int amount,
    required String bank,
    required String accountNumber,
    required String holder,
  }) async {
    try {
      await repository.withdraw(amount: amount, bank: bank, accountNumber: accountNumber, holder: holder);
      AppToast.success('Penarikan diajukan'.tr, message: 'Admin akan mentransfernya ke rekeningmu.'.tr);
      await _fetch();

      return null;
    } on ApiException catch (exception) {
      return exception.fieldErrors.isEmpty ? {'amount': exception.message} : exception.fieldErrors;
    }
  }
}
