import 'package:get/get.dart' show Get, LocalesIntl;

/// Numbers as readers of the current language write them.
abstract final class NumberText {
  static bool get _usesComma => Get.locale?.languageCode != 'en' && Get.locale?.languageCode != 'ms';

  static String decimal(double value) {
    final text = value.toStringAsFixed(1);

    return _usesComma ? text.replaceFirst('.', ',') : text;
  }

  /// 1276476 becomes 1,3 jt, 1.3M, or 1.3 juta.
  static String compact(int value) {
    final (thousand, million) = switch (Get.locale?.languageCode) {
      'en' => ('K', 'M'),
      'ms' => (' ribu', ' juta'),
      _ => (' rb', ' jt'),
    };

    return switch (value) {
      >= 999500 => _short(value / 1000000, million),
      >= 1000 => _short(value / 1000, thousand),
      _ => '$value',
    };
  }

  static String _short(double value, String unit) =>
      '${value < 10 ? decimal(value).replaceFirst(RegExp(r'[.,]0$'), '') : value.round()}$unit';
}
