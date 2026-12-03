import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

class LeaderboardController extends GetxController {
  LeaderboardController(this._repository);

  final AccountRepository _repository;

  final isThisWeek = true.obs;

  /// Null until the period was loaded.
  final rows = Rxn<List<LeaderboardRow>>();
  final error = RxnString();
  final isSaving = false.obs;
  int _request = 0;

  bool get isListed => rows.value?.any((row) => row.isMe) ?? false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void show({required bool thisWeek}) {
    if (isThisWeek.value != thisWeek) {
      isThisWeek.value = thisWeek;
      rows.value = null;
      load();
    }
  }

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && rows.value == null) {
      error.value = message;
    }
  }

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
    final request = ++_request;

    try {
      final loaded = await _repository.leaderboard(isThisWeek: isThisWeek.value);

      if (!isClosed && request == _request) {
        rows.value = loaded;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _request ? null : exception.message;
    }
  }

  /// Whether other readers see the name.
  Future<void> setListed({required bool isShown}) async {
    if (isSaving.value) {
      return;
    }

    isSaving.value = true;

    try {
      await _repository.showOnLeaderboard(isShown: isShown);
      AppToast.success(isShown ? 'Namamu tampil di papan peringkat'.tr : 'Namamu disembunyikan'.tr);
      await _fetch();
    } on ApiException catch (exception) {
      AppToast.error('Perubahan belum tersimpan'.tr, message: exception.message);
    } finally {
      if (!isClosed) {
        isSaving.value = false;
      }
    }
  }
}
