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

/// One topic of the habits, with its share of the reading time.
class HabitTopic {
  const HabitTopic({required this.name, required this.minutes, required this.share, required this.isOther, this.id});

  static HabitTopic? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final minutes = json['minutes'];
    final share = json['share'];

    return name is String
        ? HabitTopic(
            id: id is int ? id : null,
            name: name,
            minutes: minutes is num ? minutes.round() : 0,
            share: share is num ? share.round().clamp(0, 100) : 0,
            isOther: json['is_other'] == true,
          )
        : null;
  }

  /// Null for the bucket of the remaining topics.
  final int? id;

  /// In the language of the app, also for the remaining topics.
  final String name;
  final int minutes;

  /// Percent of all reading time.
  final int share;
  final bool isOther;
}

/// When of the day the reader reads, and which topics (`GET /activity/habits`).
class ActivityHabits {
  const ActivityHabits({
    required this.days,
    required this.totalMinutes,
    required this.topics,
    required this.hours,
    this.peakStart,
    this.peakEnd,
    this.partOfDay,
  });

  final int days;
  final int totalMinutes;
  final List<HabitTopic> topics;

  /// Minutes in each local hour, 0 to 23. All zero until hours were recorded.
  final List<int> hours;

  /// The busiest hours. [peakEnd] is not included and may wrap past midnight, such as 23 to 1.
  final int? peakStart;
  final int? peakEnd;

  /// `morning`, `afternoon`, `evening`, or `night`.
  final String? partOfDay;

  bool get hasHours => hours.any((minutes) => minutes > 0);

  /// The most read topic that is not the bucket of the rest.
  HabitTopic? get topTopic => topics.where((topic) => !topic.isOther).firstOrNull;

  /// Whether [hour] lies in the busiest hours.
  bool isPeak(int hour) {
    final start = peakStart;
    final end = peakEnd;

    if (start == null || end == null) {
      return false;
    }

    return start < end ? hour >= start && hour < end : hour >= start || hour < end;
  }
}
