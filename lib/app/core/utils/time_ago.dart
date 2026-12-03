import 'package:get/get.dart' show Trans;

/// How long ago something happened, such as 5 menit lalu.
abstract final class TimeAgo {
  static String of(DateTime time, {DateTime? now}) {
    final passed = (now ?? DateTime.now()).difference(time);
    String ago(String text, int count) => text.trParams({'count': '$count'});

    return switch (passed) {
      // Also when the phone's clock is a little behind.
      _ when passed.inMinutes < 1 => 'Baru saja'.tr,
      _ when passed.inHours < 1 => ago('@count menit lalu', passed.inMinutes),
      _ when passed.inDays < 1 => ago('@count jam lalu', passed.inHours),
      _ when passed.inDays < 7 => ago('@count hari lalu', passed.inDays),
      _ => '${_two(time.day)}/${_two(time.month)}/${time.year}',
    };
  }

  static String _two(int value) => '$value'.padLeft(2, '0');
}
