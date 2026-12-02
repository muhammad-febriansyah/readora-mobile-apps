import 'home_data.dart';

/// Time spent on one book on one day, reading or listening.
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.date,
    required this.book,
    required this.summaryId,
    required this.isListening,
    required this.seconds,
    required this.percent,
    required this.isCompleted,
    required this.lastAt,
    this.chapterPosition,
  });

  static ActivityItem? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final date = DateTime.tryParse('${json['date']}');
    final bookJson = json['book'];
    final book = bookJson is Map<String, dynamic> ? BookItem.tryParse(bookJson) : null;
    final summaryId = json['summary_id'];
    final seconds = json['seconds'];
    final percent = json['percent'];
    final lastAt = DateTime.tryParse('${json['last_activity_at']}');
    final chapter = json['chapter'];
    final position = chapter is Map ? chapter['position'] : null;

    if (id is! int || date == null || book == null || summaryId is! int || seconds is! int || lastAt == null) {
      return null;
    }

    return ActivityItem(
      id: id,
      date: date,
      book: book,
      summaryId: summaryId,
      isListening: json['mode'] == 'listen',
      seconds: seconds,
      percent: percent is num ? percent.round().clamp(0, 100) : 0,
      isCompleted: json['is_completed'] == true,
      lastAt: lastAt.toLocal(),
      chapterPosition: position is int ? position : null,
    );
  }

  final int id;
  final DateTime date;
  final BookItem book;
  final int summaryId;
  final bool isListening;
  final int seconds;
  final int percent;
  final bool isCompleted;
  final DateTime lastAt;
  final int? chapterPosition;
}

class ActivityHistory {
  const ActivityHistory({required this.items, required this.totals, required this.page, required this.lastPage});

  final List<ActivityItem> items;

  /// Seconds of each day on the pages loaded so far.
  final Map<DateTime, int> totals;
  final int page;
  final int lastPage;

  bool get hasMore => page < lastPage;
}

class ActivityWeek {
  const ActivityWeek({
    required this.start,
    required this.end,
    required this.seconds,
    required this.totalSeconds,
    required this.previousSeconds,
    required this.averageSeconds,
    required this.completedCount,
    required this.streakDays,
    required this.recent,
  });

  final DateTime start;
  final DateTime end;

  /// Seven days, [start] first.
  final List<int> seconds;
  final int totalSeconds;
  final int previousSeconds;
  final int averageSeconds;
  final int completedCount;
  final int streakDays;
  final List<ActivityItem> recent;
}

class ActivityMonth {
  const ActivityMonth({
    required this.month,
    required this.daysInMonth,
    required this.seconds,
    required this.totalSeconds,
    required this.activeDays,
    required this.completedCount,
    required this.topBooks,
  });

  /// Its first day.
  final DateTime month;
  final int daysInMonth;

  /// By day of the month. Days without activity are missing.
  final Map<int, int> seconds;
  final int totalSeconds;
  final int activeDays;
  final int completedCount;
  final List<BookItem> topBooks;
}

class ActivityDay {
  const ActivityDay({required this.items, required this.totalSeconds});

  final List<ActivityItem> items;
  final int totalSeconds;
}
