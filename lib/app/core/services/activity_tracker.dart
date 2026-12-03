import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/repositories/reading_repository.dart';

/// What the reader is busy with right now.
class ActivitySource {
  const ActivitySource({required this.slug, required this.summaryId, required this.chapterId});

  final String slug;
  final int summaryId;

  /// Asked when time is reported, because it changes while reading.
  final int? Function() chapterId;
}

/// Counts the time a summary is really read or heard.
///
/// Reading only counts while the reader is open, the app is in front, and the
/// screen was touched in the last two minutes. Listening counts while audio
/// plays. Both at once count as listening, so no time counts twice.
class ActivityTracker extends GetxService with WidgetsBindingObserver {
  ActivityTracker(this._repository) {
    WidgetsBinding.instance.addObserver(this);
  }

  static const _tick = Duration(seconds: 5);
  static const _reportAfter = 30;
  static const _maxReport = 120;
  static const _idleAfter = Duration(minutes: 2);

  final ReadingRepository _repository;

  ActivitySource? _reading;
  ActivitySource? _listening;
  DateTime _lastTouch = DateTime.now();
  bool _isInFront = true;
  Timer? _timer;
  final _clock = Stopwatch();

  /// Time that was counted but not reported yet.
  ActivitySource? _pendingSource;
  bool _pendingIsListening = false;
  int? _pendingChapter;
  double _pendingSeconds = 0;

  void openReader(ActivitySource source) {
    touch();
    _count();
    _reading = source;
    _run();
  }

  /// Only when [source] is still the open one: a new reader opens before the
  /// old one closes.
  void closeReader(ActivitySource source) {
    _count();

    if (identical(_reading, source)) {
      _reading = null;
    }

    _run();
  }

  void touch() => _lastTouch = DateTime.now();

  /// Null when the audio stops.
  void setListening(ActivitySource? source) {
    _count();
    _listening = source;
    _run();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _count();
    _isInFront = state == AppLifecycleState.resumed;

    if (_isInFront) {
      touch();
    } else {
      _report();
    }

    _run();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.onClose();
  }

  bool get _isReading => _reading != null && _isInFront && DateTime.now().difference(_lastTouch) < _idleAfter;

  void _run() {
    if (_listening == null && _reading == null) {
      _timer?.cancel();
      _timer = null;
      _clock
        ..stop()
        ..reset();
      _report();

      return;
    }

    _clock.start();
    _timer ??= Timer.periodic(_tick, (_) => _count());
  }

  /// Adds the time since the last call to whatever was going on.
  void _count() {
    final elapsed = _clock.elapsedMilliseconds / 1000;
    _clock.reset();

    final source = _listening ?? (_isReading ? _reading : null);

    // A phone that slept between two ticks did not read.
    if (source == null || elapsed <= 0 || elapsed > _tick.inSeconds * 6) {
      return;
    }

    final isListening = _listening != null;

    if (!identical(source, _pendingSource) || isListening != _pendingIsListening) {
      _report();
      _pendingSource = source;
      _pendingIsListening = isListening;
    }

    _pendingSeconds += elapsed;
    _pendingChapter = source.chapterId();

    if (_pendingSeconds >= _reportAfter) {
      _report();
    }
  }

  void _report() {
    final source = _pendingSource;
    final seconds = math.min(_pendingSeconds.round(), _maxReport);
    _pendingSeconds = 0;
    _pendingSource = null;

    if (source == null || seconds < 1) {
      return;
    }

    unawaited(
      _repository
          .addActivity(
            source.slug,
            source.summaryId,
            isListening: _pendingIsListening,
            seconds: seconds,
            chapterId: _pendingChapter,
          )
          // Lost without a connection. The history is not worth a retry queue.
          .catchError((Object error) => debugPrint('The activity was not reported: ${error.runtimeType}')),
    );
  }
}
