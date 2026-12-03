import 'dart:ui';

/// The colors a reader marks with. Each has a meaning, so no one has to tell
/// them apart by color alone.
enum HighlightColor {
  yellow('Penting', Color(0xFFFBE7A1), Color(0xFFB98A00)),
  green('Setuju', Color(0xFFCDEBD8), Color(0xFF23804E)),
  blue('Dicoba', Color(0xFFCFE3FB), Color(0xFF1F66B5)),
  pink('Ditanya', Color(0xFFFBD6DC), Color(0xFFBE3A54));

  const HighlightColor(this.label, this.fill, this.ink);

  /// Not translated yet.
  final String label;
  final Color fill;
  final Color ink;

  /// Behind the text of the reader. Dark paper needs a see-through shade.
  Color behind({required bool isDark}) => isDark ? ink.withValues(alpha: 0.5) : fill;

  static HighlightColor of(Object? name) =>
      values.where((color) => color.name == name).firstOrNull ?? HighlightColor.yellow;
}

/// A passage the reader marked, counted as the server does.
class Highlight {
  const Highlight({
    required this.id,
    required this.chapterId,
    required this.start,
    required this.end,
    required this.quote,
    required this.color,
    this.note,
    this.chapterPosition,
    this.chapterTitle,
    this.summaryId,
  });

  static Highlight? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final chapterId = json['chapter_id'];
    final start = json['start_offset'];
    final end = json['end_offset'];
    final quote = json['quote'];
    final note = json['note'];
    final chapter = json['chapter'];
    final position = chapter is Map ? chapter['position'] : null;
    final title = chapter is Map ? chapter['title'] : null;
    final summaryId = chapter is Map ? chapter['summary_id'] : null;

    return id is int && chapterId is int && start is int && end is int && quote is String
        ? Highlight(
            id: id,
            chapterId: chapterId,
            start: start,
            end: end,
            quote: quote,
            color: HighlightColor.of(json['color']),
            note: note is String && note.trim().isNotEmpty ? note : null,
            chapterPosition: position is int ? position : null,
            chapterTitle: title is String ? title : null,
            summaryId: summaryId is int ? summaryId : null,
          )
        : null;
  }

  /// Negative until the server has saved it.
  final int id;
  final int chapterId;
  final int start;

  /// Not part of the passage.
  final int end;
  final String quote;
  final HighlightColor color;
  final String? note;
  final int? chapterPosition;
  final String? chapterTitle;
  final int? summaryId;

  bool get isSaved => id > 0;

  Highlight copyWith({int? id, HighlightColor? color, (String?,)? note}) => Highlight(
    id: id ?? this.id,
    chapterId: chapterId,
    start: start,
    end: end,
    quote: quote,
    color: color ?? this.color,
    note: note == null ? this.note : note.$1,
    chapterPosition: chapterPosition,
    chapterTitle: chapterTitle,
    summaryId: summaryId,
  );
}
