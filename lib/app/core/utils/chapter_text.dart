import 'dart:math' as math;

import 'simple_html.dart';

/// A passage of a block, in its UTF-16 offsets.
typedef BlockRange = ({int block, int start, int end});

/// Connects the text on screen with the plain text of the server, in which
/// highlights are counted.
///
/// The server counts Unicode characters of a text with blank lines between
/// paragraphs and bullets before list items. The screen shows blocks, counted in
/// UTF-16, without either.
class ChapterText {
  ChapterText(this.blocks, String plain) : _plain = plain, _runes = plain.runes.toList() {
    _align();
  }

  static const _bullet = 0x2022;

  /// Ends of sentences, also when a quote or a bracket closes after them.
  static final _sentenceEnd = RegExp(r'''[.!?…]+["'”’)\]]*(?=\s|$)''');

  final List<HtmlBlock> blocks;
  final String _plain;
  final List<int> _runes;

  /// For each block and UTF-16 offset, the position in the plain text. Empty
  /// when the two texts do not match.
  final _positions = <List<int>>[];

  /// False when the texts differ. Nothing is marked then, rather than the wrong
  /// words.
  bool get isUsable => _positions.isNotEmpty;

  static bool _isSpace(int rune) =>
      rune == 0x20 || (rune >= 0x09 && rune <= 0x0D) || rune == 0xA0 || rune == 0x2028 || rune == 0x2029;

  String textOf(int block) => blocks[block].runs.map((run) => run.text).join();

  void _align() {
    final found = <List<int>>[];
    var position = 0;

    for (var block = 0; block < blocks.length; block++) {
      final positions = <int>[];
      var isFirst = true;

      for (final rune in textOf(block).runes) {
        if (_isSpace(rune)) {
          positions.add(math.min(position, math.max(_runes.length - 1, 0)));

          while (position < _runes.length && _isSpace(_runes[position])) {
            position++;
          }

          continue;
        }

        // Blank lines, and the bullet of a list item before its first letter.
        while (position < _runes.length &&
            (_isSpace(_runes[position]) || (isFirst && _runes[position] == _bullet && rune != _bullet))) {
          position++;
        }

        if (position >= _runes.length || _runes[position] != rune) {
          return;
        }

        isFirst = false;
        positions.add(position);

        // An emoji takes two places on screen and one on the server.
        if (rune > 0xFFFF) {
          positions.add(position);
        }

        position++;
      }

      found.add(positions);
    }

    _positions.addAll(found);
  }

  /// Where a passage on screen is in the plain text. The end is not part of it.
  ({int start, int end, String quote})? toServer(List<BlockRange> ranges) {
    int? start;
    int? end;

    for (final (:block, start: from, end: to) in ranges) {
      if (!isUsable || block >= _positions.length) {
        return null;
      }

      final positions = _positions[block];
      final text = textOf(block);
      var first = from.clamp(0, positions.length);
      var last = to.clamp(0, positions.length) - 1;

      while (first <= last && _isSpace(text.codeUnitAt(first))) {
        first++;
      }
      while (last >= first && _isSpace(text.codeUnitAt(last))) {
        last--;
      }

      if (first > last) {
        continue;
      }

      start = math.min(start ?? positions[first], positions[first]);
      end = math.max(end ?? 0, positions[last] + 1);
    }

    return start == null || end == null || start >= end
        ? null
        : (start: start, end: end, quote: String.fromCharCodes(_runes.sublist(start, end)));
  }

  /// Where a highlight is now. An admin may have changed the text since, so its
  /// words decide. Null when they are gone.
  ({int start, int end})? locate({required int start, required int end, required String quote}) {
    if (start >= 0 &&
        start < end &&
        end <= _runes.length &&
        String.fromCharCodes(_runes.sublist(start, end)) == quote) {
      return (start: start, end: end);
    }

    if (quote.isEmpty) {
      return null;
    }

    int? nearest;

    for (var index = _plain.indexOf(quote); index >= 0; index = _plain.indexOf(quote, index + 1)) {
      final found = _plain.substring(0, index).runes.length;

      if (nearest == null || (found - start).abs() < (nearest - start).abs()) {
        nearest = found;
      }
    }

    return nearest == null ? null : (start: nearest, end: nearest + quote.runes.length);
  }

  /// The part of a block inside a passage of the plain text. Null for none.
  ({int start, int end})? inBlock(int block, {required int start, required int end}) {
    if (!isUsable || block >= _positions.length) {
      return null;
    }

    final positions = _positions[block];
    int? first;
    var last = 0;

    for (var index = 0; index < positions.length; index++) {
      if (positions[index] >= start && positions[index] < end) {
        first ??= index;
        last = index + 1;
      }
    }

    return first == null ? null : (start: first, end: last);
  }

  List<({int start, int end})> sentencesOf(int block) => splitSentences(textOf(block));

  /// The sentences of a text without the spaces between them.
  static List<({int start, int end})> splitSentences(String text) {
    final sentences = <({int start, int end})>[];
    var start = 0;

    void add(int end) {
      while (start < end && _isSpace(text.codeUnitAt(start))) {
        start++;
      }

      var last = end;

      while (last > start && _isSpace(text.codeUnitAt(last - 1))) {
        last--;
      }

      if (last > start) {
        sentences.add((start: start, end: last));
      }

      start = end;
    }

    for (final match in _sentenceEnd.allMatches(text)) {
      add(match.end);
    }

    add(text.length);

    return sentences;
  }
}
