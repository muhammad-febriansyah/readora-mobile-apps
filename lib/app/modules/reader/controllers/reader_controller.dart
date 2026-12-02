import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/activity_tracker.dart';
import '../../../core/services/language_service.dart';
import '../../../core/services/playback_service.dart';
import '../../../core/services/reader_settings.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/membership_plan.dart';
import '../../../data/models/readable_summary.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/annotation_repository.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/reading_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';
import '../../assistant_chat/libbi_room_opening.dart';
import 'reader_highlights.dart';

/// Route argument of the reader: where to start instead of where it was left.
class ReaderOpening {
  const ReaderOpening({required this.chapterId});

  final int chapterId;
}

class ReaderController extends GetxController {
  ReaderController({
    required this.slug,
    required this.summaryId,
    required this._reading,
    required this._books,
    required this.playback,
    required this._tracker,
    required this.settings,
    required this._language,
    required this._annotations,
    this.startChapterId,
  });

  static String tagOf(String slug, int summaryId) => '$slug/$summaryId';

  final String slug;
  final int summaryId;
  final int? startChapterId;
  final ReadingRepository _reading;
  final BookRepository _books;
  final PlaybackService playback;
  final ActivityTracker _tracker;
  final ReaderSettings settings;
  final LanguageService _language;
  final AnnotationRepository _annotations;
  late final highlights = ReaderHighlights(_annotations, slug);
  final _workers = <Worker>[];

  /// Null until the first successful load.
  final summary = Rxn<ReadableSummary>();
  final loadError = RxnString();
  final chapterIndex = 0.obs;

  /// How far the text of this chapter was scrolled, from 0 to 1.
  final chapterProgress = 0.0.obs;
  final isSaved = false.obs;
  final isLiked = false.obs;
  final isFinished = false.obs;
  final related = <BookItem>[].obs;

  bool _isChangingSaved = false;
  bool _isChangingLiked = false;
  late final _activity = ActivitySource(slug: slug, summaryId: summaryId, chapterId: () => chapter?.id);
  Timer? _saveTimer;

  SummaryChapter? get chapter => summary.value?.chapters.elementAtOrNull(chapterIndex.value);

  bool get isLastChapter => chapterIndex.value >= (summary.value?.chapters.length ?? 1) - 1;

  bool get isLockedHere => isLastChapter && (summary.value?.lockedChapters ?? 0) > 0;

  bool get isPlayingThis => playback.isCurrent(slug, summaryId);

  /// The audio is in another chapter than the text.
  bool get isAudioElsewhere => isPlayingThis && playback.chapterIndex.value != chapterIndex.value;

  /// Over the whole summary, from 0 to 100.
  int get percent {
    final count = summary.value?.chaptersCount ?? 0;

    return count == 0 ? 0 : ((chapterIndex.value + chapterProgress.value) * 100 / count).round().clamp(0, 100);
  }

  @override
  void onInit() {
    super.onInit();
    _workers.addAll([ever(_language.current, (_) => load()), ever(playback.chapterIndex, _followAudio)]);
    load();
  }

  @override
  void onClose() {
    for (final worker in _workers) {
      worker.dispose();
    }
    _saveTimer?.cancel();
    highlights.dispose();
    _saveProgress();
    _tracker.closeReader(_activity);
    super.onClose();
  }

  Future<void> load() async {
    loadError.value = null;

    try {
      final loaded = await _reading.load(slug, summaryId);

      if (isClosed) {
        return;
      }

      final isFirst = summary.value == null;
      highlights.forgetTexts();
      summary.value = loaded;
      unawaited(highlights.load());
      isSaved.value = loaded.isSaved;
      isLiked.value = loaded.isLiked;

      if (isFirst) {
        final resumeAt = loaded.chapters.indexWhere((chapter) => chapter.id == loaded.progress.chapterId);
        // A finished summary starts over.
        final startAt = loaded.chapters.indexWhere((chapter) => chapter.id == startChapterId);
        chapterIndex.value = startAt >= 0
            ? startAt
            : loaded.progress.isCompleted || resumeAt < 0
            ? 0
            : resumeAt;
        _tracker.openReader(_activity);
        _scheduleSave();
      } else if (chapterIndex.value >= loaded.chapters.length) {
        chapterIndex.value = 0;
      }
    } on ApiException catch (error) {
      if (!isClosed && summary.value == null) {
        loadError.value = error.message;
      }
    }
  }

  /// Any touch shows that someone is still reading.
  void touch() => _tracker.touch();

  void onScroll(double fraction) {
    chapterProgress.value = fraction.clamp(0.0, 1.0);
    _tracker.touch();
    _scheduleSave();
  }

  void showChapter(int index) {
    final count = summary.value?.chapters.length ?? 0;

    if (index >= count) {
      AppToast.warning('Bab ini terkunci'.tr, message: 'Berlangganan untuk membaca sampai selesai.'.tr);

      return;
    }

    if (index >= 0 && index != chapterIndex.value) {
      highlights.reset();
      chapterIndex.value = index;
      chapterProgress.value = 0;
      _tracker.touch();
      _scheduleSave();
    }
  }

  Future<void> next() async {
    if (isLockedHere) {
      await openPlans();
    } else if (isLastChapter) {
      await finish();
    } else {
      showChapter(chapterIndex.value + 1);
    }
  }

  void previous() => showChapter(chapterIndex.value - 1);

  void goToAudio() => showChapter(playback.chapterIndex.value);

  Future<void> finish() async {
    _saveTimer?.cancel();
    chapterProgress.value = 1;
    isFinished.value = true;

    try {
      await _reading.saveProgress(slug, summaryId, chapterId: chapter?.id, percent: 100, isCompleted: true);
    } on ApiException catch (error) {
      AppToast.error('Penyelesaian belum tersimpan'.tr, message: error.message);
    }

    try {
      final detail = await _books.detail(slug);

      if (!isClosed) {
        related.assignAll(detail.related);
      }
    } on ApiException catch (error) {
      debugPrint('The next books were not loaded: ${error.statusCode}');
    }
  }

  /// Back to the text from the page at the end.
  void readAgain() {
    isFinished.value = false;
    chapterIndex.value = 0;
    chapterProgress.value = 0;
  }

  Future<void> listen() async {
    final current = summary.value;

    if (current?.audio == null) {
      AppToast.warning('Audio buku ini belum tersedia'.tr);
    } else if (isPlayingThis) {
      await playback.toggle();
    } else {
      await playback.open(current!, from: chapter?.audioStart);
    }
  }

  /// Brings a chapter to the screen that Libbi or a note pointed at.
  void showChapterWithId(int id) {
    isFinished.value = false;
    showChapter(summary.value?.chapters.indexWhere((chapter) => chapter.id == id) ?? -1);
  }

  Future<void> openRoom() async {
    final current = summary.value;

    if (current != null) {
      await LibbiRoomOpening(book: current.book, chapterId: isFinished.value ? null : chapter?.id).open();
    }
  }

  /// Talks about a passage. The words wait in the field of the room.
  Future<void> discuss(String quote, {required int chapterId}) async {
    final current = summary.value;

    if (current == null) {
      return;
    }

    // A message holds a thousand characters, the question included.
    const longest = 700;
    final short = quote.characters.length > longest ? '${quote.characters.take(longest)}…' : quote;
    highlights.reset();
    await LibbiRoomOpening(
      book: current.book,
      chapterId: chapterId,
      draft: 'Jelaskan bagian ini: “@quote”'.trParams({'quote': short}),
    ).open();
  }

  Future<void> openPlayer() async {
    await Get.toNamed<void>(AppLinks.audioPlayer(slug: slug, summaryId: summaryId));
  }

  Future<void> openPlans() async {
    final current = summary.value;
    await Get.toNamed<void>(
      Routes.PLANS,
      arguments: current == null
          ? null
          : PlansOpening(
              book: current.book,
              lockedChapters: current.lockedChapters,
              chaptersCount: current.chaptersCount,
            ),
    );
    await load();
  }

  Future<void> openBook(BookOpening opening) async {
    await Get.offNamed<void>(AppLinks.bookDetail(opening.book.slug), arguments: opening);
  }

  Future<void> openComments() async {
    final current = summary.value;

    if (current != null) {
      await Get.offNamed<void>(
        AppLinks.bookDetail(slug),
        arguments: BookOpening(book: current.book, showsComments: true),
      );
    }
  }

  /// Changes at once and goes back when the server refuses.
  Future<void> toggleSaved() async {
    if (_isChangingSaved) {
      return;
    }

    _isChangingSaved = true;
    final target = !isSaved.value;
    isSaved.value = target;

    try {
      await _books.setSaved(slug, isSaved: target);
    } on ApiException catch (error) {
      isSaved.value = !target;
      AppToast.error('Gagal mengubah simpanan'.tr, message: error.message);
    } finally {
      _isChangingSaved = false;
    }
  }

  Future<void> toggleLiked() async {
    if (_isChangingLiked) {
      return;
    }

    _isChangingLiked = true;
    final target = !isLiked.value;
    isLiked.value = target;

    try {
      await _books.setLiked(slug, isLiked: target);
    } on ApiException catch (error) {
      isLiked.value = !target;
      AppToast.error('Gagal mengubah suka'.tr, message: error.message);
    } finally {
      _isChangingLiked = false;
    }
  }

  Future<void> report(String category, String? message) async {
    try {
      await _reading.report(slug, summaryId, category: category, chapterId: chapter?.id, message: message);
      AppToast.success('Laporan diterima'.tr, message: 'Terima kasih sudah membantu.'.tr);
    } on ApiException catch (error) {
      AppToast.error('Laporan gagal dikirim'.tr, message: error.fieldErrors['message'] ?? error.message);
    }
  }

  /// The text moves on with the audio, unless the reader went somewhere else.
  void _followAudio(int audioChapter) {
    if (isPlayingThis && playback.isPlaying.value && audioChapter == chapterIndex.value + 1) {
      showChapter(audioChapter);
    }
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 3), _saveProgress);
  }

  Future<void> _saveProgress() async {
    final current = summary.value;

    // The audio saves its own position, and the end was saved already.
    if (current == null || isFinished.value || (isPlayingThis && playback.isPlaying.value)) {
      return;
    }

    try {
      await _reading.saveProgress(slug, summaryId, chapterId: chapter?.id, percent: percent);
    } on ApiException catch (error) {
      debugPrint('The progress was not saved: ${error.statusCode}');
    }
  }
}
