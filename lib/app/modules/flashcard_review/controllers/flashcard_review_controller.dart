import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/annotation.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/annotation_repository.dart';

/// Goes through the cards that are due, one at a time.
class FlashcardReviewController extends GetxController {
  FlashcardReviewController(this._repository);

  final AnnotationRepository _repository;

  /// Null until the first successful load.
  final cards = Rxn<List<Flashcard>>();
  final error = RxnString();
  final index = 0.obs;
  final isBackShown = false.obs;
  final isSaving = false.obs;

  Flashcard? get card => cards.value?.elementAtOrNull(index.value);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    error.value = null;

    try {
      final due = await _repository.flashcards(onlyDue: true);

      if (!isClosed) {
        cards.value = due.items;
        index.value = 0;
        isBackShown.value = false;
      }
    } on ApiException catch (exception) {
      if (!isClosed && cards.value == null) {
        error.value = exception.message;
      }
    }
  }

  void flip() => isBackShown.toggle();

  Future<void> rate(int rating) async {
    final current = card;

    if (current == null || isSaving.value) {
      return;
    }

    isSaving.value = true;

    try {
      await _repository.review(current.id, rating);

      if (!isClosed) {
        index.value++;
        isBackShown.value = false;
      }
    } on ApiException catch (exception) {
      AppToast.error('Penilaian belum tersimpan'.tr, message: exception.message);
    } finally {
      if (!isClosed) {
        isSaving.value = false;
      }
    }
  }

  Future<void> delete() async {
    final current = card;

    if (current == null) {
      return;
    }

    final isConfirmed = await AppDialog.confirm(
      title: 'Hapus flashcard ini?'.tr,
      message: 'Yang dihapus tidak bisa dikembalikan.'.tr,
      confirmLabel: 'Hapus'.tr,
      isDestructive: true,
    );

    if (!isConfirmed) {
      return;
    }

    try {
      await _repository.deleteFlashcard(current.id);

      if (!isClosed) {
        cards.value = [...?cards.value?.where((card) => card.id != current.id)];
        isBackShown.value = false;
      }
    } on ApiException catch (exception) {
      AppToast.error('Gagal dihapus'.tr, message: exception.message);
    }
  }
}
