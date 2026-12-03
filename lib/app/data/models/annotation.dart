import 'home_data.dart';

/// A note or a highlight of the reader.
class Annotation {
  const Annotation({
    required this.id,
    required this.isNote,
    required this.text,
    required this.book,
    this.note,
    this.color,
    this.isFromLibbi = false,
    this.chapterId,
    this.chapterPosition,
    this.summaryId,
  });

  static Annotation? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final text = json['text'];
    final bookJson = json['book'];
    final book = bookJson is Map<String, dynamic> ? BookItem.tryParse(bookJson) : null;
    final chapter = json['chapter'];
    final note = json['note'];
    final color = json['color'];
    int? number(String key) => chapter is Map && chapter[key] is int ? chapter[key] as int : null;

    return id is int && text is String && book != null
        ? Annotation(
            id: id,
            isNote: json['type'] == 'note',
            text: text,
            book: book,
            note: note is String && note.trim().isNotEmpty ? note : null,
            color: color is String ? color : null,
            isFromLibbi: json['source'] == 'libbi',
            chapterId: number('id'),
            chapterPosition: number('position'),
            summaryId: number('summary_id'),
          )
        : null;
  }

  final int id;
  final bool isNote;
  final String text;
  final BookItem book;

  /// What the reader wrote next to a highlight.
  final String? note;
  final String? color;
  final bool isFromLibbi;
  final int? chapterId;
  final int? chapterPosition;
  final int? summaryId;
}

class Flashcard {
  const Flashcard({required this.id, required this.front, required this.back, this.book});

  static Flashcard? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final front = json['front'];
    final back = json['back'];
    final book = json['book'];
    final bookId = book is Map ? book['id'] : null;
    final slug = book is Map ? book['slug'] : null;
    final title = book is Map ? book['title'] : null;
    final cover = book is Map ? book['cover_url'] : null;

    return id is int && front is String && back is String
        ? Flashcard(
            id: id,
            front: front,
            back: back,
            book: bookId is int && slug is String && title is String
                ? (id: bookId, slug: slug, title: title, coverUrl: cover is String ? cover : null)
                : null,
          )
        : null;
  }

  final int id;
  final String front;
  final String back;

  /// The book the card was made from. Null for cards of no book, or from older servers.
  final ({int id, String slug, String title, String? coverUrl})? book;
}
