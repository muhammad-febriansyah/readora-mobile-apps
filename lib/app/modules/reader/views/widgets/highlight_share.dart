import 'package:get/get.dart' show Get, GetNavigation, Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/chapter_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/highlight.dart';
import 'highlight_share_page.dart';

/// Shares a passage as a picture. Long ones are shortened by their reader, never
/// by the app.
abstract final class HighlightShare {
  /// More than this is too small to read in a story.
  static const maxLength = 240;

  static Future<void> open({
    required String quote,
    required String bookTitle,
    required String? chapterTitle,
    required HighlightColor color,
  }) async {
    final text = quote.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim();
    final chosen = text.characters.length <= maxLength ? text : await _choose(text);

    if (chosen == null) {
      return;
    }

    await Navigator.of(Get.context!).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            HighlightSharePage(text: chosen, bookTitle: bookTitle, chapterTitle: chapterTitle, color: color),
      ),
    );
  }

  static Future<String?> _choose(String text) {
    final sentences = [for (final (:start, :end) in ChapterText.splitSentences(text)) text.substring(start, end)];

    return sentences.length < 2
        ? Future.value(text)
        : AppSheet.show<String>(
            title: 'Pilih kalimatnya'.tr,
            builder: (_) => _Sentences(sentences: sentences),
          );
  }
}

class _Sentences extends StatefulWidget {
  const _Sentences({required this.sentences});

  final List<String> sentences;

  @override
  State<_Sentences> createState() => _SentencesState();
}

class _SentencesState extends State<_Sentences> {
  final _chosen = <int>{0};

  /// Sentences that do not follow each other are kept apart.
  String get _text {
    final sorted = _chosen.toList()..sort();
    final buffer = StringBuffer();

    for (final (place, index) in sorted.indexed) {
      if (place > 0) {
        buffer.write(index == sorted[place - 1] + 1 ? ' ' : ' … ');
      }

      buffer.write(widget.sentences[index]);
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final length = _text.characters.length;
    // One long sentence alone is fine: it only gets smaller letters.
    final fits = _chosen.isNotEmpty && (length <= HighlightShare.maxLength || _chosen.length == 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Sorotanmu terlalu panjang untuk satu kartu. Pilih sampai @count huruf.'.trParams({
            'count': '${HighlightShare.maxLength}',
          }),
          style: text.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final (index, sentence) in widget.sentences.indexed)
          AppCheckbox(
            value: _chosen.contains(index),
            label: sentence,
            onChanged: (isChosen) => setState(() => isChosen ? _chosen.add(index) : _chosen.remove(index)),
          ),
        const SizedBox(height: 14),
        Semantics(
          liveRegion: true,
          child: Text(
            '@count dari @total'.trParams({'count': '$length', 'total': '${HighlightShare.maxLength}'}),
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Buat kartu'.tr,
          size: AppButtonSize.lg,
          onPressed: fits ? () => Navigator.of(context).pop(_text) : null,
        ),
      ],
    );
  }
}
