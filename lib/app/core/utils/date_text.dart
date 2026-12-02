import 'package:get/get.dart' show Trans;

/// Dates and lengths of time in the language of the app.
abstract final class DateText {
  static const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _longWeekdays = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Hari Minggu'];
  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember', //
  ];

  static String weekday(DateTime date) => weekdays[date.weekday - 1].tr;

  static String monthName(DateTime date) => _months[date.month - 1].tr;

  static String dayMonth(DateTime date) => '${date.day} ${monthName(date)}';

  static String dayMonthYear(DateTime date) => '${dayMonth(date)} ${date.year}';

  static String monthYear(DateTime date) => '${monthName(date)} ${date.year}';

  /// Selasa, 1 Desember
  static String longDay(DateTime date) => '${_longWeekdays[date.weekday - 1].tr}, ${date.day} ${monthName(date)}';

  /// Today and yesterday by name.
  static String nearDay(DateTime date, {DateTime? now}) {
    final today = now ?? DateTime.now();

    return switch (DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays) {
      0 => 'Hari ini'.tr,
      1 => 'Kemarin'.tr,
      _ => longDay(date),
    };
  }

  /// 24 – 30 November, or 28 November – 4 Desember.
  static String range(DateTime start, DateTime end) => start.month == end.month
      ? '${start.day} – ${end.day} ${monthName(end)}'
      : '${start.day} ${monthName(start)} – ${end.day} ${monthName(end)}';

  static String time(DateTime date) => '${_two(date.hour)}.${_two(date.minute)}';

  /// Whole minutes. Anything that counted is at least one.
  static int minutes(int seconds) => seconds <= 0 ? 0 : (seconds / 60).round().clamp(1, 1 << 31);

  /// 12 menit, or 4 jam 12 mnt.
  static String length(int seconds) {
    final total = minutes(seconds);

    return total < 60
        ? '@minutes menit'.trParams({'minutes': '$total'})
        : '@hours jam @minutes mnt'.trParams({'hours': '${total ~/ 60}', 'minutes': '${total % 60}'});
  }

  static String _two(int value) => '$value'.padLeft(2, '0');
}
