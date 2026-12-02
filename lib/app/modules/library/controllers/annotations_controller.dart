import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/annotation.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/annotation_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';
import '../../reader/controllers/reader_controller.dart';

/// Notes and highlights, and how many flashcards wait today.
class AnnotationsController extends PagedController<Annotation> {
  AnnotationsController(this.repository);

  final AnnotationRepository repository;
  final dueCards = 0.obs;

  @override
  Future<Paged<Annotation>> fetch(int page) => repository.list(page: page);

  @override
  Object keyOf(Annotation item) => (item.isNote, item.id);

  /// The notes show even when the flashcards could not be counted.
  @override
  Future<void> alsoLoad() async {
    try {
      final due = await repository.flashcards(onlyDue: true);

      if (!isClosed) {
        dueCards.value = due.total;
      }
    } on ApiException catch (error) {
      debugPrint('The flashcards were not counted: ${error.statusCode}');
    }
  }

  Future<void> openFlashcards() async {
    await Get.toNamed<void>(Routes.FLASHCARD_REVIEW);
    await alsoLoad();
  }

  Future<void> open(Annotation item) async {
    final summaryId = item.summaryId;
    final chapterId = item.chapterId;

    if (summaryId != null && chapterId != null) {
      await Get.toNamed<void>(
        AppLinks.reader(slug: item.book.slug, summaryId: summaryId),
        arguments: ReaderOpening(chapterId: chapterId),
      );
    } else {
      await Get.toNamed<void>(AppLinks.bookDetail(item.book.slug), arguments: BookOpening(book: item.book));
    }
  }

  Future<bool> edit(Annotation note, String body) async {
    try {
      await repository.updateNote(note.id, body);
      await load();

      return true;
    } on ApiException catch (exception) {
      AppToast.error('Catatan gagal disimpan'.tr, message: exception.message);

      return false;
    }
  }

  Future<void> delete(Annotation item) async {
    final isConfirmed = await AppDialog.confirm(
      title: item.isNote ? 'Hapus catatan?'.tr : 'Hapus highlight?'.tr,
      message: 'Yang dihapus tidak bisa dikembalikan.'.tr,
      confirmLabel: 'Hapus'.tr,
      isDestructive: true,
    );

    if (!isConfirmed) {
      return;
    }

    try {
      await repository.delete(item);
      remove(item);
      AppToast.success('Sudah dihapus'.tr);
    } on ApiException catch (exception) {
      AppToast.error('Gagal dihapus'.tr, message: exception.message);
    }
  }

  Future<bool> addFlashcard({required String front, required String back, int? highlightId}) async {
    try {
      await repository.addFlashcard(front: front, back: back, highlightId: highlightId);
      await alsoLoad();
      AppToast.success('Flashcard dibuat'.tr);

      return true;
    } on ApiException catch (exception) {
      AppToast.error('Flashcard gagal dibuat'.tr, message: exception.message);

      return false;
    }
  }
}
