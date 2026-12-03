import 'dart:ui';

import 'home_data.dart';

/// A summary with its text and audio (`GET /books/{slug}/summaries/{id}`).
class ReadableSummary {
  const ReadableSummary({
    required this.id,
    required this.book,
    required this.color,
    required this.minutes,
    required this.chapters,
    required this.chaptersCount,
    required this.isLocked,
    required this.isSaved,
    required this.isLiked,
    this.keyPoints = const [],
    this.reflectionHtml,
    this.audio,
    this.progress = const SummaryProgress(),
  });

  /// Throws a [FormatException] when the answer holds no text.
  factory ReadableSummary.fromJson(Map<String, dynamic> json, {required DateTime receivedAt}) {
    final id = json['id'];
    final bookJson = json['book'];
    final book = bookJson is Map<String, dynamic> ? BookItem.tryParse(bookJson) : null;
    final minutes = json['duration_minutes'];
    final chapters = listOf(json['chapters'], SummaryChapter.tryParse);
    final chaptersCount = json['chapters_count'];
    final keyPoints = json['key_points'];
    final reflection = json['reflection'];
    final audio = json['audio'];
    final progress = json['progress'];

    if (id is! int || book == null || minutes is! int || chapters.isEmpty) {
      throw const FormatException('The summary is incomplete.');
    }

    return ReadableSummary(
      id: id,
      book: book,
      color: parseHexColor(bookJson is Map ? bookJson['cover_color'] : null),
      minutes: minutes,
      chapters: chapters,
      chaptersCount: chaptersCount is int && chaptersCount > chapters.length ? chaptersCount : chapters.length,
      isLocked: json['is_preview'] == true,
      isSaved: bookJson is Map && bookJson['is_saved'] == true,
      isLiked: bookJson is Map && bookJson['is_liked'] == true,
      keyPoints: [
        if (keyPoints is List)
          for (final point in keyPoints)
            if (point is String && point.trim().isNotEmpty) point,
      ],
      reflectionHtml: reflection is String && reflection.trim().isNotEmpty ? reflection : null,
      audio: audio is Map<String, dynamic> ? SummaryAudioSource.tryParse(audio, receivedAt: receivedAt) : null,
      progress: progress is Map<String, dynamic> ? SummaryProgress.fromJson(progress) : const SummaryProgress(),
    );
  }

  final int id;
  final BookItem book;
  final Color color;
  final int minutes;

  /// Only the ones the reader may open.
  final List<SummaryChapter> chapters;
  final int chaptersCount;

  /// The reader needs a membership for the rest.
  final bool isLocked;
  final bool isSaved;
  final bool isLiked;
  final List<String> keyPoints;
  final String? reflectionHtml;
  final SummaryAudioSource? audio;
  final SummaryProgress progress;

  int get lockedChapters => chaptersCount - chapters.length;

  /// About how long one chapter takes, at least a minute.
  int minutesOf(SummaryChapter chapter) {
    final words = chapters.fold(0, (sum, item) => sum + item.wordCount);
    final total = isLocked ? minutes * chapters.length / chaptersCount : minutes.toDouble();

    return words == 0 ? 1 : (total * chapter.wordCount / words).round().clamp(1, minutes < 1 ? 1 : minutes);
  }

  /// The chapter that is heard at [position].
  int chapterAt(Duration position) {
    var index = 0;

    for (final (candidate, chapter) in chapters.indexed) {
      final start = chapter.audioStart;

      // A little tolerance, or a jump to a chapter could land just before it.
      if (start != null && start <= position + const Duration(milliseconds: 300)) {
        index = candidate;
      }
    }

    return index;
  }
}

class SummaryChapter {
  const SummaryChapter({
    required this.id,
    required this.position,
    required this.title,
    required this.html,
    this.plainText = '',
    this.audioStart,
  });

  static SummaryChapter? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final position = json['position'];
    final title = json['title'];
    final html = json['content'];
    final plainText = json['content_text'];
    final start = json['audio_start_seconds'];

    if (id is! int || position is! int || title is! String || html is! String) {
      return null;
    }

    return SummaryChapter(
      id: id,
      position: position,
      title: title,
      html: html,
      plainText: plainText is String ? plainText : '',
      audioStart: start is num ? Duration(milliseconds: (start * 1000).round()) : null,
    );
  }

  final int id;
  final int position;
  final String title;
  final String html;

  /// The text in which highlights are counted.
  final String plainText;
  final Duration? audioStart;

  int get wordCount => html.replaceAll(RegExp('<[^>]*>'), ' ').trim().split(RegExp(r'\s+')).length;
}

class SummaryAudioSource {
  const SummaryAudioSource({required this.url, required this.duration, required this.expiresAt});

  static SummaryAudioSource? tryParse(Map<String, dynamic> json, {required DateTime receivedAt}) {
    final url = json['url'];
    final seconds = json['duration_seconds'];
    final expiresIn = json['expires_in_seconds'];

    if (url is! String) {
      return null;
    }

    return SummaryAudioSource(
      url: url,
      duration: Duration(seconds: seconds is num ? seconds.round() : 0),
      expiresAt: receivedAt.add(Duration(seconds: expiresIn is int ? expiresIn : 600)),
    );
  }

  final String url;
  final Duration duration;

  /// The link is signed and stops working then.
  final DateTime expiresAt;

  bool get isExpiring => DateTime.now().isAfter(expiresAt.subtract(const Duration(minutes: 2)));
}

class SummaryProgress {
  const SummaryProgress({
    this.chapterId,
    this.audioPosition = Duration.zero,
    this.percent = 0,
    this.isCompleted = false,
  });

  factory SummaryProgress.fromJson(Map<String, dynamic> json) {
    final chapterId = json['chapter_id'];
    final audioSecond = json['audio_second'];
    final percent = json['percent'];

    return SummaryProgress(
      chapterId: chapterId is int ? chapterId : null,
      audioPosition: Duration(seconds: audioSecond is int ? audioSecond : 0),
      percent: percent is num ? percent.round().clamp(0, 100) : 0,
      isCompleted: json['is_completed'] == true,
    );
  }

  final int? chapterId;
  final Duration audioPosition;
  final int percent;
  final bool isCompleted;
}
