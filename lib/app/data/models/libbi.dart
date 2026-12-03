import 'dart:ui';

import 'home_data.dart';

/// How a reader and Libbi talk about a book.
enum LibbiMode { ask, apply, quiz, debate }

/// How many messages are left (`GET /assistant`, and after every answer).
class LibbiUsage {
  const LibbiUsage({required this.remainingToday, required this.tokenBalance, required this.tokenCost});

  static LibbiUsage? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }

    int number(String key) => json[key] is int ? json[key] as int : 0;

    return LibbiUsage(
      remainingToday: number('remaining_today'),
      tokenBalance: number('token_balance'),
      tokenCost: number('token_cost'),
    );
  }

  final int remainingToday;
  final int tokenBalance;

  /// Zero when messages cannot be paid with tokens.
  final int tokenCost;

  /// Messages the tokens still pay for, after the free ones.
  int get paidMessages => tokenCost > 0 ? tokenBalance ~/ tokenCost : 0;

  bool get canAsk => remainingToday > 0 || paidMessages > 0;
}

class LibbiStatus {
  const LibbiStatus({required this.isAvailable, required this.usage});

  final bool isAvailable;
  final LibbiUsage usage;
}

/// A room in the list.
class LibbiRoomItem {
  const LibbiRoomItem({
    required this.id,
    required this.title,
    this.book,
    this.lastMessage,
    this.isLastFromLibbi = false,
    this.updatedAt,
  });

  static LibbiRoomItem? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final book = json['book'];
    final last = json['last_message'];
    final content = last is Map ? last['content'] : null;

    return id is int && title is String
        ? LibbiRoomItem(
            id: id,
            title: title,
            book: book is Map<String, dynamic> ? BookItem.tryParse(book) : null,
            lastMessage: content is String ? content : null,
            isLastFromLibbi: last is Map && last['role'] == 'assistant',
            updatedAt: DateTime.tryParse('${json['updated_at']}')?.toLocal(),
          )
        : null;
  }

  final int id;
  final String title;

  /// Null for a chat that is not about one book.
  final BookItem? book;
  final String? lastMessage;
  final bool isLastFromLibbi;
  final DateTime? updatedAt;
}

/// Everything in a room.
class LibbiRoom {
  const LibbiRoom({
    required this.messages,
    this.conversationId,
    this.book,
    this.color = const Color(0xFF016040),
    this.chapters = const [],
  });

  final int? conversationId;
  final BookItem? book;
  final Color color;
  final List<LibbiChapter> chapters;

  /// The oldest first.
  final List<LibbiMessage> messages;
}

class LibbiChapter {
  const LibbiChapter({required this.id, required this.position, required this.title});

  static LibbiChapter? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final position = json['position'];
    final title = json['title'];

    return id is int && position is int && title is String
        ? LibbiChapter(id: id, position: position, title: title)
        : null;
  }

  final int id;
  final int position;
  final String title;
}

/// A chapter an answer comes from.
class LibbiSource {
  const LibbiSource({required this.chapterId, required this.summaryId, required this.position, required this.title});

  static LibbiSource? tryParse(Map<String, dynamic> json) {
    final chapterId = json['chapter_id'];
    final summaryId = json['summary_id'];
    final position = json['position'];
    final title = json['title'];

    return chapterId is int && summaryId is int && position is int && title is String
        ? LibbiSource(chapterId: chapterId, summaryId: summaryId, position: position, title: title)
        : null;
  }

  final int chapterId;
  final int summaryId;
  final int position;
  final String title;
}

class LibbiQuiz {
  const LibbiQuiz({required this.number, required this.total, this.isCorrect, this.question, this.choices = const []});

  static LibbiQuiz? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }

    final number = json['number'];
    final total = json['total'];
    final question = json['question'];
    final isCorrect = json['is_correct'];
    final choices = json['choices'];

    return number is int && total is int
        ? LibbiQuiz(
            number: number,
            total: total,
            isCorrect: isCorrect is bool ? isCorrect : null,
            question: question is String ? question : null,
            choices: choices is List ? [...choices.whereType<String>()] : const [],
          )
        : null;
  }

  final int number;
  final int total;

  /// Whether the answer before this message was right. Null for the first one.
  final bool? isCorrect;

  /// Null once the quiz is over.
  final String? question;

  /// Empty for an open question.
  final List<String> choices;
}

class LibbiMessage {
  const LibbiMessage({
    required this.id,
    required this.isFromReader,
    required this.content,
    this.sources = const [],
    this.suggestions = const [],
    this.quiz,
    this.books = const [],
    this.isReported = false,
  });

  static LibbiMessage? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final content = json['content'];
    final suggestions = json['suggestions'];

    return id is int && content is String
        ? LibbiMessage(
            id: id,
            isFromReader: json['role'] == 'user',
            content: content,
            sources: listOf(json['sources'], LibbiSource.tryParse),
            suggestions: suggestions is List ? [...suggestions.whereType<String>()] : const [],
            quiz: LibbiQuiz.tryParse(json['quiz']),
            books: listOf(json['books'], BookItem.tryParse),
            isReported: json['is_reported'] == true,
          )
        : null;
  }

  final int id;
  final bool isFromReader;
  final String content;
  final List<LibbiSource> sources;
  final List<String> suggestions;
  final LibbiQuiz? quiz;

  /// Books Libbi recommends.
  final List<BookItem> books;
  final bool isReported;

  LibbiMessage asReported() => LibbiMessage(
    id: id,
    isFromReader: isFromReader,
    content: content,
    sources: sources,
    suggestions: suggestions,
    quiz: quiz,
    books: books,
    isReported: true,
  );
}
