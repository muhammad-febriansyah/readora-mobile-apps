import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/chapter_text.dart';
import '../../../core/utils/simple_html.dart';
import '../../../data/models/highlight.dart';
import '../../../data/models/readable_summary.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/annotation_repository.dart';

/// Text the reader selected and may mark.
typedef TextPick = ({int chapterId, int start, int end, String quote});

/// The marked passages of a book, what is selected, and the marker tool.
class ReaderHighlights {
  ReaderHighlights(this._repository, this._slug);

  /// The server keeps at most this many characters of a passage.
  static const maxQuote = 2000;

  final AnnotationRepository _repository;
  final String _slug;

  final all = <Highlight>[].obs;

  /// Whether a tap marks a whole sentence.
  final isMarking = false.obs;
  final color = HighlightColor.yellow.obs;

  /// Selected text that is not marked yet.
  final pick = Rxn<TextPick>();

  /// The marked passage whose panel is open.
  final selectedId = RxnInt();

  /// Goes up when the selection on screen should disappear.
  final clearSelection = 0.obs;

  final _texts = <int, ChapterText>{};
  int _nextId = -1;
  bool _isDisposed = false;

  Highlight? get selected => all.where((highlight) => highlight.id == selectedId.value).firstOrNull;

  bool get hasPanel => isMarking.value || pick.value != null || selected != null;

  void dispose() => _isDisposed = true;

  ChapterText textOf(SummaryChapter chapter) =>
      _texts.putIfAbsent(chapter.id, () => ChapterText(SimpleHtml.parse(chapter.html), chapter.plainText));

  /// The text of the chapters was loaded again.
  void forgetTexts() => _texts.clear();

  Future<void> load() async {
    try {
      final loaded = await _repository.highlights(_slug);

      if (!_isDisposed) {
        // Those that are still being saved stay.
        all.assignAll([...loaded, ...all.where((highlight) => !highlight.isSaved)]);
      }
    } on ApiException catch (error) {
      debugPrint('The highlights were not loaded: ${error.statusCode}');
    }
  }

  List<Highlight> of(int chapterId) => [...all.where((highlight) => highlight.chapterId == chapterId)];

  /// Null when its words are no longer in the chapter.
  ({int start, int end})? place(SummaryChapter chapter, Highlight highlight) =>
      textOf(chapter).locate(start: highlight.start, end: highlight.end, quote: highlight.quote);

  void toggleMarking() {
    close();
    isMarking.toggle();
  }

  void select(Highlight highlight) {
    pick.value = null;
    selectedId.value = highlight.id;
  }

  void show(TextPick? value) {
    if (value != null) {
      selectedId.value = null;
    }

    pick.value = value;
  }

  /// Closes the panel, but not the marker tool.
  void close() {
    selectedId.value = null;

    if (pick.value != null) {
      pick.value = null;
      clearSelection.value++;
    }
  }

  /// Closes everything, such as when another chapter opens.
  void reset() {
    close();
    isMarking.value = false;
  }

  /// Marks a sentence, or opens the panel of the passage that is already there.
  void tapSentence(SummaryChapter chapter, TextPick sentence) {
    final existing = of(chapter.id).where((highlight) {
      final place = this.place(chapter, highlight);

      return place != null && place.start < sentence.end && place.end > sentence.start;
    }).firstOrNull;

    if (existing != null) {
      select(existing);
    } else {
      add(sentence, color.value);
    }
  }

  /// Shows at once and disappears again when the server refuses.
  Future<Highlight?> add(TextPick passage, HighlightColor color, {String? note}) async {
    if (passage.quote.runes.length > maxQuote) {
      AppToast.warning('Teksnya terlalu panjang'.tr, message: 'Pilih bagian yang lebih pendek.'.tr);

      return null;
    }

    this.color.value = color;
    final draft = Highlight(
      id: _nextId--,
      chapterId: passage.chapterId,
      start: passage.start,
      end: passage.end,
      quote: passage.quote,
      color: color,
      note: note,
    );
    all.add(draft);

    if (pick.value != null) {
      pick.value = null;
      clearSelection.value++;
    }

    try {
      final id = await _repository.addHighlight(draft);

      if (_isDisposed) {
        return null;
      }

      // The color may have changed while it was being saved.
      final current = all.where((highlight) => highlight.id == draft.id).firstOrNull ?? draft;
      final saved = current.copyWith(id: id);
      final isOpen = selectedId.value == draft.id;
      all.assignAll([...all.where((highlight) => highlight.id != draft.id && highlight.id != id), saved]);

      if (isOpen) {
        selectedId.value = id;
      }

      if (current.color != draft.color) {
        await _repository.updateHighlight(saved);
      }

      return saved;
    } on ApiException catch (exception) {
      if (!_isDisposed) {
        all.removeWhere((highlight) => highlight.id == draft.id);
        AppToast.error('Sorotan belum tersimpan'.tr, message: exception.message);
      }

      return null;
    }
  }

  Future<void> setColor(Highlight highlight, HighlightColor value) async {
    color.value = value;
    await _update(highlight, highlight.copyWith(color: value));
  }

  Future<bool> setNote(Highlight highlight, String note) =>
      _update(highlight, highlight.copyWith(note: (note.trim().isEmpty ? null : note.trim(),)));

  Future<bool> _update(Highlight before, Highlight after) async {
    _replace(after);

    if (!after.isSaved) {
      return true;
    }

    try {
      await _repository.updateHighlight(after);

      return true;
    } on ApiException catch (exception) {
      if (!_isDisposed) {
        _replace(before);
        AppToast.error('Perubahan belum tersimpan'.tr, message: exception.message);
      }

      return false;
    }
  }

  void _replace(Highlight highlight) =>
      all.assignAll([for (final old in all) old.id == highlight.id ? highlight : old]);

  Future<void> delete(Highlight highlight) async {
    final position = all.indexOf(highlight);
    all.remove(highlight);
    selectedId.value = null;

    if (!highlight.isSaved) {
      return;
    }

    try {
      await _repository.deleteHighlight(highlight.id);
    } on ApiException catch (exception) {
      if (!_isDisposed) {
        all.insert(position.clamp(0, all.length), highlight);
        AppToast.error('Gagal dihapus'.tr, message: exception.message);
      }
    }
  }

  Future<void> copy(String quote) async {
    await Clipboard.setData(ClipboardData(text: quote));
    close();
    AppToast.success('Teks disalin'.tr);
  }

  Future<bool> addFlashcard({required String front, required String back, Highlight? highlight}) async {
    try {
      await _repository.addFlashcard(
        front: front,
        back: back,
        highlightId: highlight != null && highlight.isSaved ? highlight.id : null,
      );
      AppToast.success('Flashcard dibuat'.tr);

      return true;
    } on ApiException catch (exception) {
      AppToast.error('Flashcard gagal dibuat'.tr, message: exception.message);

      return false;
    }
  }
}
