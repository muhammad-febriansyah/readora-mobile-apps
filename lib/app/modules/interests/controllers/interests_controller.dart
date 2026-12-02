import 'dart:async';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/book_category.dart';
import '../../../data/models/home_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/interest_repository.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';

/// Route argument of the interests page when it follows a registration.
enum InterestsOrigin { register }

class InterestsController extends GetxController {
  InterestsController(this._repository, Object? origin) : isAfterRegister = origin == InterestsOrigin.register;

  final InterestRepository _repository;

  /// New readers continue to the next step. Others return to their profile.
  final bool isAfterRegister;

  final categories = <BookCategory>[].obs;
  final selectedIds = <int>{}.obs;
  final isLoading = true.obs;
  final isSaving = false.obs;

  /// Null unless the page could not be loaded.
  final loadError = RxnString();

  /// What the server has.
  final _savedIds = <int>{}.obs;

  /// Books the chosen topics would bring to the home page.
  final preview = <BookItem>[].obs;
  final isPreviewLoading = false.obs;
  final previewError = RxnString();
  Worker? _previewWorker;
  int _previewRequest = 0;

  bool get hasChanges => !setEquals(selectedIds.toSet(), _savedIds.toSet());

  /// A new reader picks at least one or skips. A profile may be cleared.
  bool get canSave =>
      loadError.value == null && !isLoading.value && (isAfterRegister ? selectedIds.isNotEmpty : hasChanges);

  @override
  void onInit() {
    super.onInit();
    // Waits for a pause in tapping, so quick taps send one request.
    _previewWorker = debounce(selectedIds, (_) => loadPreview(), time: const Duration(milliseconds: 450));
    load();
  }

  @override
  void onClose() {
    _previewWorker?.dispose();
    super.onClose();
  }

  Future<void> loadPreview() async {
    final request = ++_previewRequest;
    final ids = selectedIds.toList();
    previewError.value = null;

    if (ids.isEmpty) {
      preview.clear();
      isPreviewLoading.value = false;

      return;
    }

    isPreviewLoading.value = true;

    try {
      final books = await _repository.preview(ids);

      if (!isClosed && request == _previewRequest) {
        preview.assignAll(books);
      }
    } on ApiException catch (error) {
      if (!isClosed && request == _previewRequest) {
        previewError.value = error.message;
      }
    } finally {
      if (!isClosed && request == _previewRequest) {
        isPreviewLoading.value = false;
      }
    }
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = null;

    try {
      final loadedCategories = await _repository.categories();
      final savedIds = isAfterRegister ? <int>{} : await _repository.selectedIds();

      if (isClosed) {
        return;
      }

      // A saved topic without published books has no chip, so it could never be removed.
      final shown = {for (final category in loadedCategories) category.id};
      final visibleIds = savedIds.intersection(shown);
      categories.assignAll(loadedCategories);
      _savedIds.assignAll(visibleIds);
      selectedIds.assignAll(visibleIds);
    } on ApiException catch (error) {
      loadError.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  void toggle(int categoryId) {
    if (selectedIds.remove(categoryId)) {
      return;
    }

    if (selectedIds.length >= InterestRepository.maxInterests) {
      AppToast.warning('Maksimal @count minat'.trParams({'count': '${InterestRepository.maxInterests}'}));

      return;
    }

    selectedIds.add(categoryId);
  }

  Future<void> save() async {
    if (isSaving.value || !canSave) {
      return;
    }

    isSaving.value = true;

    try {
      final ids = selectedIds.toSet();
      await _repository.save(ids);

      if (isClosed) {
        return;
      }

      _savedIds.assignAll(ids);

      if (isAfterRegister) {
        skip();
      } else {
        AppToast.success('Minat baca disimpan'.tr);
        Get.back<void>();

        if (Get.isRegistered<HomeController>()) {
          unawaited(Get.find<HomeController>().load());
        }
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        AppToast.error('Gagal menyimpan minat'.tr, message: error.message);
      }
    } finally {
      isSaving.value = false;
    }
  }

  /// Asks before a choice that was not saved is lost.
  Future<void> leave() async {
    if (isSaving.value) {
      return;
    }

    final canLeave =
        !hasChanges ||
        await AppDialog.confirm(
          title: 'Keluar tanpa menyimpan?'.tr,
          message: 'Perubahan minat kamu belum disimpan.'.tr,
          confirmLabel: 'Keluar'.tr,
          cancelLabel: 'Lanjut memilih'.tr,
        );

    if (canLeave && !isClosed) {
      Get.back<void>();
    }
  }

  void skip() => Get.offAllNamed<void>(Routes.VERIFY_EMAIL);
}
