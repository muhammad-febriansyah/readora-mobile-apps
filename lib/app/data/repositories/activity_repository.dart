import 'package:dio/dio.dart';

import '../../core/utils/reader_clock.dart';
import '../models/home_data.dart';
import '../models/reading_activity.dart';
import '../providers/api_exception.dart';

/// What the reader did on which day. Every method throws an [ApiException].
class ActivityRepository {
  const ActivityRepository(this._api);

  final Dio _api;

  static String _date(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

  static String _two(int value) => value.toString().padLeft(2, '0');

  static int _int(Object? value) => value is num ? value.round() : 0;

  Future<ActivityHistory> history({int page = 1}) async {
    final body = await _get('/activity', {'page': page});
    final totals = body['totals'];
    final meta = body['meta'];

    return ActivityHistory(
      items: listOf(body['data'], ActivityItem.tryParse),
      totals: {
        if (totals is Map)
          for (final MapEntry(:key, :value) in totals.entries) ?DateTime.tryParse('$key'): _int(value),
      },
      page: meta is Map ? _int(meta['current_page']) : page,
      lastPage: meta is Map ? _int(meta['last_page']) : page,
    );
  }

  Future<ActivityWeek> week({DateTime? end}) async {
    final body = await _get('/activity/week', {'end': ?(end == null ? null : _date(end))});
    final data = body['data'];
    final json = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final days = json['days'];
    final start = DateTime.tryParse('${json['start']}') ?? DateTime.now();

    return ActivityWeek(
      start: start,
      end: DateTime.tryParse('${json['end']}') ?? start,
      seconds: [
        if (days is List)
          for (final day in days)
            if (day is Map) _int(day['seconds']),
      ],
      totalSeconds: _int(json['total_seconds']),
      previousSeconds: _int(json['previous_total_seconds']),
      averageSeconds: _int(json['average_seconds']),
      completedCount: _int(json['completed_count']),
      streakDays: _int(json['streak_days']),
      recent: listOf(json['recent'], ActivityItem.tryParse),
    );
  }

  Future<ActivityMonth> month(DateTime month) async {
    final body = await _get('/activity/month', {'month': _date(month).substring(0, 7)});
    final data = body['data'];
    final json = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final days = json['days'];

    return ActivityMonth(
      month: DateTime(month.year, month.month),
      daysInMonth: DateTime(month.year, month.month + 1, 0).day,
      seconds: {
        if (days is Map)
          for (final MapEntry(:key, :value) in days.entries) ?DateTime.tryParse('$key')?.day: _int(value),
      },
      totalSeconds: _int(json['total_seconds']),
      activeDays: _int(json['active_days']),
      completedCount: _int(json['completed_count']),
      topBooks: listOf(json['top_books'], BookItem.tryParse),
    );
  }

  Future<ActivityDay> day(DateTime date) async {
    final body = await _get('/activity/day', {'date': _date(date)});

    return ActivityDay(items: listOf(body['data'], ActivityItem.tryParse), totalSeconds: _int(body['total_seconds']));
  }

  /// The last 30 days: topics and the hours of the day.
  Future<ActivityHabits> habits() async {
    final body = await _get('/activity/habits', const {});
    final data = body['data'];
    final json = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final hours = json['hours'];
    final peak = json['peak_hours'];
    final peakStart = peak is Map ? peak['start'] : null;
    final peakEnd = peak is Map ? peak['end'] : null;
    final part = json['part_of_day'];

    return ActivityHabits(
      days: json['days'] is int ? json['days'] as int : 30,
      totalMinutes: _int(json['total_minutes']),
      topics: listOf(json['topics'], HabitTopic.tryParse),
      hours: [for (var hour = 0; hour < 24; hour++) hours is List && hour < hours.length ? _int(hours[hour]) : 0],
      peakStart: peakStart is int ? peakStart % 24 : null,
      peakEnd: peakEnd is int ? peakEnd % 24 : null,
      partOfDay: part is String ? part : null,
    );
  }

  Future<void> deleteAll() => guardApi(() => _api.delete<void>('/activity'));

  Future<Map<String, dynamic>> _get(String path, Map<String, Object> query) async {
    final response = await guardApi(
      () =>
          _api.get<Map<String, dynamic>>(path, queryParameters: {...query, 'utc_offset': ReaderClock.utcOffsetMinutes}),
    );

    return response.data ?? const {};
  }
}
