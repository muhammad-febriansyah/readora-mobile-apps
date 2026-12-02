import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

/// The membership of the reader: its card, who shares it, and the last order.
class SeatsController extends GetxController {
  SeatsController(this.repository, this.auth);

  final AccountRepository repository;
  final AuthService auth;

  /// Null until the first successful load.
  final overview = Rxn<AccountOverview>();

  /// Null when the plan is for one person.
  final seats = Rxn<SeatPlan>();
  final error = RxnString();
  final isInviting = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && overview.value == null) {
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
      final [loadedOverview as AccountOverview, loadedSeats as SeatPlan?] = await Future.wait<Object?>([
        repository.overview(),
        repository.seats(),
      ]);

      if (!isClosed) {
        overview.value = loadedOverview;
        seats.value = loadedSeats;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed ? null : exception.message;
    }
  }

  Future<void> invite() async {
    if (isInviting.value) {
      return;
    }

    isInviting.value = true;

    try {
      final code = await repository.invite();
      await _fetch();
      await share(code);
    } on ApiException catch (exception) {
      AppToast.error('Undangan gagal dibuat'.tr, message: exception.fieldErrors['seat'] ?? exception.message);
    } finally {
      if (!isClosed) {
        isInviting.value = false;
      }
    }
  }

  Future<void> share(String code) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Gabung paket keluargaku di Readora. Buka Profil, Tukar kode keluarga, lalu masukkan @code.'.trParams({
            'code': code,
          }),
          // iPads show the menu at a place on the screen.
          sharePositionOrigin: Rect.fromLTWH(Get.width / 2, Get.height / 2, 1, 1),
        ),
      );
    } on PlatformException catch (_) {
      await copy(code);
    }
  }

  Future<void> copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    AppToast.success('Kode disalin'.tr);
  }

  Future<void> cancelInvite(int id) => _confirmed(
    title: 'Batalkan undangan?'.tr,
    message: 'Kodenya tidak bisa dipakai lagi.'.tr,
    action: 'Batalkan undangan'.tr,
    request: () => repository.cancelInvite(id),
  );

  Future<void> remove(int id, String name) => _confirmed(
    title: 'Keluarkan @name?'.trParams({'name': name}),
    message: 'Aksesnya ke ringkasan berakhir sekarang.'.tr,
    action: 'Keluarkan'.tr,
    request: () => repository.removeSeat(id),
  );

  Future<void> _confirmed({
    required String title,
    required String message,
    required String action,
    required Future<void> Function() request,
  }) async {
    if (!await AppDialog.confirm(title: title, message: message, confirmLabel: action, isDestructive: true)) {
      return;
    }

    try {
      await request();
      await _fetch();
    } on ApiException catch (exception) {
      AppToast.error('Perubahan belum tersimpan'.tr, message: exception.message);
    }
  }
}
