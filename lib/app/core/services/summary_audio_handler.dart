import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Connects the player with the lock screen, the notification, and headphones.
class SummaryAudioHandler extends BaseAudioHandler with SeekHandler {
  SummaryAudioHandler() {
    player.playbackEventStream.listen((_) => _announce(), onError: (Object _) => _announce());
    player.speedStream.listen((_) => _announce());
  }

  static const step = Duration(seconds: 15);

  final player = AudioPlayer();

  /// Set by the playback service, which knows the chapters.
  Future<void> Function()? onNext;
  Future<void> Function()? onPrevious;
  Future<void> Function()? onPlay;

  @override
  Future<void> play() => onPlay?.call() ?? player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> fastForward() => seekBy(step);

  @override
  Future<void> rewind() => seekBy(-step);

  @override
  Future<void> skipToNext() async => onNext?.call();

  @override
  Future<void> skipToPrevious() async => onPrevious?.call();

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  Future<void> seekBy(Duration change) {
    final end = player.duration ?? Duration.zero;
    final target = player.position + change;

    return player.seek(target < Duration.zero ? Duration.zero : (target > end ? end : target));
  }

  void _announce() {
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.rewind,
          player.playing ? MediaControl.pause : MediaControl.play,
          MediaControl.fastForward,
        ],
        systemActions: const {MediaAction.seek, MediaAction.skipToNext, MediaAction.skipToPrevious},
        androidCompactActionIndices: const [0, 1, 2],
        processingState: switch (player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: player.playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
      ),
    );
  }
}
