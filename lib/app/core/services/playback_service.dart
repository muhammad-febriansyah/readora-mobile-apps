import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/models/readable_summary.dart';
import '../../data/providers/api_exception.dart';
import '../../data/repositories/reading_repository.dart';
import '../config/app_config.dart';
import '../utils/app_toast.dart';
import 'activity_tracker.dart';
import 'summary_audio_handler.dart';

/// Plays one summary at a time, also while other pages are open.
class PlaybackService extends GetxService {
  PlaybackService(this._handler, this._repository, this._tracker, this._config) {
    _handler
      ..onNext = nextChapter
      ..onPrevious = previousChapter
      ..onPlay = play;
    _subscriptions.addAll([
      _player.positionStream.listen(_onPosition),
      _player.playerStateStream.listen(_onState),
      _player.durationStream.listen(
        (value) => duration.value = value ?? summary.value?.audio?.duration ?? Duration.zero,
      ),
      _player.errorStream.listen(_onError),
    ]);
  }

  static const speeds = [0.8, 1.0, 1.2, 1.5, 2.0];
  static const sleepMinutes = [5, 10, 15, 30];
  static const _saveEvery = Duration(seconds: 20);

  final SummaryAudioHandler _handler;
  final ReadingRepository _repository;
  final ActivityTracker _tracker;
  final AppConfig _config;
  final _subscriptions = <StreamSubscription<Object?>>[];

  AudioPlayer get _player => _handler.player;

  /// Null until something was played.
  final summary = Rxn<ReadableSummary>();
  final position = Duration.zero.obs;
  final duration = Duration.zero.obs;
  final chapterIndex = 0.obs;
  final isPlaying = false.obs;

  /// Waiting for the network.
  final isLoading = false.obs;
  final speed = 1.0.obs;

  /// Null while the timer is off.
  final sleepChoice = RxnInt();
  final stopsAfterChapter = false.obs;

  Timer? _sleepTimer;
  DateTime? _lastSave;
  bool _isRenewing = false;
  ActivitySource? _activity;

  SummaryChapter? get chapter => summary.value?.chapters.elementAtOrNull(chapterIndex.value);

  bool isCurrent(String slug, int summaryId) => summary.value?.book.slug == slug && summary.value?.id == summaryId;

  static Future<PlaybackService> start({
    required ReadingRepository repository,
    required ActivityTracker tracker,
    required AppConfig config,
  }) async {
    SummaryAudioHandler handler;

    try {
      handler = await AudioService.init(
        builder: SummaryAudioHandler.new,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.readora.readora.audio',
          androidNotificationChannelName: 'Audio',
          androidNotificationOngoing: true,
          fastForwardInterval: SummaryAudioHandler.step,
          rewindInterval: SummaryAudioHandler.step,
        ),
      );
    } catch (error) {
      // Audio still plays, only without the lock screen.
      debugPrint('The media controls are unavailable: ${error.runtimeType}');
      handler = SummaryAudioHandler();
    }

    final service = PlaybackService(handler, repository, tracker, config);

    try {
      await service._configureSession();
    } catch (error) {
      debugPrint('The audio session is unavailable: ${error.runtimeType}');
    }

    return service;
  }

  /// Plays a summary from [from], or from where the reader stopped.
  Future<void> open(ReadableSummary next, {Duration? from, bool startsPlaying = true}) async {
    final audio = next.audio;

    if (audio == null) {
      return;
    }

    await _saveProgress();
    final start = from ?? (next.progress.isCompleted ? Duration.zero : next.progress.audioPosition);
    summary.value = next;
    duration.value = audio.duration;
    position.value = start;
    chapterIndex.value = next.chapterAt(start);
    _activity = ActivitySource(slug: next.book.slug, summaryId: next.id, chapterId: () => chapter?.id);
    _announce();

    if (await _setSource(audio, start) && startsPlaying) {
      unawaited(_player.play());
    }
  }

  Future<void> play() async {
    final current = summary.value;

    if (current == null) {
      return;
    }

    // Starts over once the end was reached.
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }

    if (current.audio?.isExpiring ?? true) {
      await _renew(startsPlaying: true);
    } else {
      unawaited(_player.play());
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> toggle() => isPlaying.value ? pause() : play();

  Future<void> seek(Duration target) => _player.seek(target);

  Future<void> forward() => _handler.fastForward();

  Future<void> backward() => _handler.rewind();

  Future<void> nextChapter() => _jump(chapterIndex.value + 1);

  /// The start of this chapter first, then the one before.
  Future<void> previousChapter() {
    final start = chapter?.audioStart ?? Duration.zero;

    return _jump(position.value - start > const Duration(seconds: 4) ? chapterIndex.value : chapterIndex.value - 1);
  }

  Future<void> playChapter(int index) async {
    await _jump(index);
    await play();
  }

  Future<void> setSpeed(double value) async {
    speed.value = value;
    await _player.setSpeed(value);
  }

  /// Null turns the timer off.
  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    sleepChoice.value = minutes;
    _sleepTimer = minutes == null
        ? null
        : Timer(Duration(minutes: minutes), () {
            sleepChoice.value = null;
            pause();
          });
  }

  /// Stops the audio and hides every mini player.
  Future<void> close() async {
    await _saveProgress();
    await _handler.stop();
    summary.value = null;
    setSleepTimer(null);
    stopsAfterChapter.value = false;
  }

  @override
  void onClose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _sleepTimer?.cancel();
    super.onClose();
  }

  /// The player itself pauses for calls and unplugged headphones.
  Future<void> _configureSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
  }

  Future<bool> _setSource(SummaryAudioSource audio, Duration start) async {
    isLoading.value = true;

    try {
      final loaded = await _player.setAudioSource(AudioSource.uri(Uri.parse(audio.url)), initialPosition: start);
      duration.value = loaded ?? audio.duration;
      await _player.setSpeed(speed.value);

      return true;
    } on PlayerInterruptedException {
      // Another summary was opened in the meantime.
      return false;
    } catch (error) {
      debugPrint('The audio was not loaded: ${error.runtimeType}');
      AppToast.error('Audio gagal diputar'.tr, message: 'Periksa koneksi internet kamu lalu coba lagi.'.tr);

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Asks for a new link and goes on from the same second.
  Future<void> _renew({required bool startsPlaying}) async {
    final current = summary.value;

    if (current == null || _isRenewing) {
      return;
    }

    _isRenewing = true;
    isLoading.value = true;

    try {
      final fresh = await _repository.load(current.book.slug, current.id);

      // The reader may have opened another summary meanwhile.
      if (!identical(summary.value, current)) {
        return;
      }

      final audio = fresh.audio;

      if (audio == null) {
        AppToast.error('Audio gagal diputar'.tr);

        return;
      }

      summary.value = fresh;

      if (await _setSource(audio, position.value) && startsPlaying) {
        unawaited(_player.play());
      }
    } on ApiException catch (error) {
      AppToast.error('Audio gagal diputar'.tr, message: error.message);
    } finally {
      _isRenewing = false;
      isLoading.value = false;
    }
  }

  Future<void> _jump(int index) async {
    final start = summary.value?.chapters.elementAtOrNull(index < 0 ? 0 : index)?.audioStart;

    if (start != null) {
      await _player.seek(start);
    }
  }

  void _onPosition(Duration value) {
    final current = summary.value;

    if (current == null || _player.processingState == ProcessingState.idle) {
      return;
    }

    position.value = value;
    final index = current.chapterAt(value);

    if (index != chapterIndex.value) {
      final movedOn = index == chapterIndex.value + 1;
      chapterIndex.value = index;
      _announce();

      if (movedOn && stopsAfterChapter.value && isPlaying.value) {
        stopsAfterChapter.value = false;
        pause();
      }
    }

    final lastSave = _lastSave;

    if (isPlaying.value && (lastSave == null || DateTime.now().difference(lastSave) >= _saveEvery)) {
      unawaited(_saveProgress());
    }
  }

  void _onState(PlayerState state) {
    final isOver = state.processingState == ProcessingState.completed;
    final plays = state.playing && !isOver && state.processingState != ProcessingState.idle;
    isLoading.value =
        state.processingState == ProcessingState.loading || state.processingState == ProcessingState.buffering;

    if (plays != isPlaying.value) {
      isPlaying.value = plays;
      _tracker.setListening(plays ? _activity : null);

      if (!plays) {
        unawaited(_saveProgress(isCompleted: isOver));
      }
    }

    if (isOver && state.playing) {
      // Otherwise the player would report that it still plays.
      unawaited(_player.pause());
    }
  }

  void _onError(PlayerException error) {
    debugPrint('The audio stopped: ${error.code}');

    if (summary.value?.audio?.isExpiring ?? false) {
      _renew(startsPlaying: true);
    } else {
      AppToast.error('Audio gagal diputar'.tr, message: 'Periksa koneksi internet kamu lalu coba lagi.'.tr);
    }
  }

  Future<void> _saveProgress({bool isCompleted = false}) async {
    final current = summary.value;

    if (current == null || duration.value == Duration.zero) {
      return;
    }

    _lastSave = DateTime.now();

    try {
      await _repository.saveProgress(
        current.book.slug,
        current.id,
        chapterId: chapter?.id,
        percent: (position.value.inMilliseconds * 100 / duration.value.inMilliseconds).round().clamp(0, 100),
        audioSecond: position.value.inSeconds,
        isCompleted: isCompleted,
      );
    } on ApiException catch (error) {
      debugPrint('The audio position was not saved: ${error.statusCode}');
    }
  }

  void _announce() {
    final current = summary.value;
    final cover = _config.mediaUrl(current?.book.coverUrl);

    if (current == null) {
      return;
    }

    _handler.mediaItem.add(
      MediaItem(
        id: '${current.book.slug}/${current.id}',
        title: chapter?.title ?? current.book.title,
        album: current.book.title,
        artist: current.book.authorLine,
        duration: duration.value,
        artUri: cover == null ? null : Uri.tryParse(cover),
      ),
    );
  }
}
