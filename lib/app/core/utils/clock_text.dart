/// A duration as 1.41 or 1.02.30, the way Indonesian clocks are written.
abstract final class ClockText {
  static String of(Duration duration) {
    final total = duration.isNegative ? 0 : duration.inSeconds;
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    final seconds = '${total % 60}'.padLeft(2, '0');

    return hours > 0 ? '$hours.${'$minutes'.padLeft(2, '0')}.$seconds' : '$minutes.$seconds';
  }
}
