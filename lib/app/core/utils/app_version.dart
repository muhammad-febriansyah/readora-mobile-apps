/// Compares versions such as `1.4.0` or `1.4.0+12`. The build number after
/// `+` does not count.
abstract final class AppVersion {
  /// Negative when [a] is older than [b], null when either cannot be read.
  static int? compare(String a, String b) {
    final left = _parts(a);
    final right = _parts(b);

    if (left == null || right == null) {
      return null;
    }

    for (var index = 0; index < 3; index++) {
      final difference = left[index] - right[index];

      if (difference != 0) {
        return difference;
      }
    }

    return 0;
  }

  /// False when either version cannot be read, so a typo never locks readers out.
  static bool isOlder(String version, String than) => (compare(version, than) ?? 0) < 0;

  static List<int>? _parts(String version) {
    final numbers = version.trim().split('+').first.split('-').first.split('.');

    if (numbers.isEmpty || numbers.length > 3) {
      return null;
    }

    final parts = [for (final number in numbers) int.tryParse(number)];

    return parts.contains(null) || parts.any((part) => part! < 0)
        ? null
        : [...parts.cast<int>(), ...List.filled(3 - parts.length, 0)];
  }
}
