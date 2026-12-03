import 'dart:async';

import 'package:get/get.dart';

/// Counts down until an email may be sent again. Dispose it in `onClose`.
class ResendTimer {
  /// The server sends at most one link a minute to the same address.
  static const _waitSeconds = 60;

  final secondsLeft = 0.obs;
  Timer? _timer;

  bool get isWaiting => secondsLeft.value > 0;

  void start() {
    _timer?.cancel();
    secondsLeft.value = _waitSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      secondsLeft.value--;

      if (!isWaiting) {
        timer.cancel();
      }
    });
  }

  void reset() {
    _timer?.cancel();
    secondsLeft.value = 0;
  }

  void dispose() => _timer?.cancel();
}
