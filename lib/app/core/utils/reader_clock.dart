/// The phone's own day. The server counts streaks and activity by it.
abstract final class ReaderClock {
  static int get utcOffsetMinutes => DateTime.now().timeZoneOffset.inMinutes;
}
