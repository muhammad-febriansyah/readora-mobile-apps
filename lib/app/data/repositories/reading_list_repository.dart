import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/home_data.dart';
import '../models/reading_list.dart';
import '../providers/api_exception.dart';

/// Playlists and reading plans. Every method throws an [ApiException].
class ReadingListRepository {
  const ReadingListRepository(this._api);

  final Dio _api;

  static String? _date(DateTime? date) => date == null
      ? null
      : '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<List<Playlist>> playlists() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/playlists'));

    return listOf(response.data?['data'], Playlist.tryParse);
  }

  Future<Playlist> createPlaylist(String name) async {
    final response = await guardApi(() => _api.post<Map<String, dynamic>>('/playlists', data: {'name': name}));
    final data = response.data?['data'];
    final playlist = data is Map<String, dynamic> ? Playlist.tryParse(data) : null;

    return playlist ?? (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }

  Future<void> renamePlaylist(int id, String name) =>
      guardApi(() => _api.patch<void>('/playlists/$id', data: {'name': name}));

  Future<void> deletePlaylist(int id) => guardApi(() => _api.delete<void>('/playlists/$id'));

  Future<void> setPlaylistBooks(int id, List<BookItem> books) => guardApi(
    () => _api.put<void>(
      '/playlists/$id/books',
      data: {
        'book_ids': [...books.map((book) => book.id).nonNulls],
      },
    ),
  );

  Future<List<ReadingPlan>> plans() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/reading-plans'));

    return listOf(response.data?['data'], ReadingPlan.tryParse);
  }

  /// Creates a plan, or changes the one with [id].
  Future<ReadingPlan> savePlan({
    int? id,
    required String title,
    required String? goal,
    required DateTime? targetDate,
    required List<BookItem> books,
  }) async {
    final data = {
      'title': title,
      'goal': goal,
      'target_date': _date(targetDate),
      'book_ids': [...books.map((book) => book.id).nonNulls],
    };

    final response = await guardApi(
      () => id == null
          ? _api.post<Map<String, dynamic>>('/reading-plans', data: data)
          : _api.patch<Map<String, dynamic>>('/reading-plans/$id', data: data),
    );
    final body = response.data?['data'];
    final plan = body is Map<String, dynamic> ? ReadingPlan.tryParse(body) : null;

    return plan ?? (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }

  Future<void> setCompleted(int planId, int bookId, {required bool isCompleted}) =>
      guardApi(() => _api.put<void>('/reading-plans/$planId/books/$bookId', data: {'is_completed': isCompleted}));

  Future<void> deletePlan(int id) => guardApi(() => _api.delete<void>('/reading-plans/$id'));
}
