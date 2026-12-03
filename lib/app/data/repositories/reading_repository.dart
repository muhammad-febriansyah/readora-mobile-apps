import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/reader_clock.dart';
import '../models/readable_summary.dart';
import '../providers/api_exception.dart';

/// Text, audio, progress, and time of summaries. Every method throws an
/// [ApiException].
class ReadingRepository {
  const ReadingRepository(this._api);

  final Dio _api;

  static String _path(String slug, int summaryId) => '/books/${Uri.encodeComponent(slug)}/summaries/$summaryId';

  Future<ReadableSummary> load(String slug, int summaryId) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>(_path(slug, summaryId)));
    final data = response.data?['data'];

    try {
      return ReadableSummary.fromJson(data as Map<String, dynamic>, receivedAt: DateTime.now());
    } catch (_) {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }
  }

  Future<void> saveProgress(
    String slug,
    int summaryId, {
    int? chapterId,
    int? percent,
    int? audioSecond,
    bool isCompleted = false,
  }) => guardApi(
    () => _api.put<void>(
      '${_path(slug, summaryId)}/progress',
      data: {
        'chapter_id': ?chapterId,
        'percent': ?percent,
        'audio_second': ?audioSecond,
        if (isCompleted) 'is_completed': true,
        'utc_offset': ReaderClock.utcOffsetMinutes,
      },
    ),
  );

  Future<void> addActivity(
    String slug,
    int summaryId, {
    required bool isListening,
    required int seconds,
    int? chapterId,
  }) => guardApi(
    () => _api.post<void>(
      '${_path(slug, summaryId)}/activity',
      data: {
        'mode': isListening ? 'listen' : 'read',
        'seconds': seconds,
        'chapter_id': ?chapterId,
        'utc_offset': ReaderClock.utcOffsetMinutes,
      },
    ),
  );

  Future<void> report(String slug, int summaryId, {required String category, int? chapterId, String? message}) =>
      guardApi(
        () => _api.post<void>(
          '${_path(slug, summaryId)}/reports',
          data: {'category': category, 'chapter_id': ?chapterId, 'message': ?message},
        ),
      );
}
