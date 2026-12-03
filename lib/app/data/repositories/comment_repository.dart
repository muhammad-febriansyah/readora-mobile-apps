import 'package:dio/dio.dart';

import '../models/book_comment.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// Comments on books. Every method throws an [ApiException].
class CommentRepository {
  const CommentRepository(this._api);

  final Dio _api;

  Future<CommentPage> list(String slug, {int page = 1}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>(
        '/books/${Uri.encodeComponent(slug)}/comments',
        queryParameters: {'page': page},
      ),
    );
    final meta = response.data?['meta'];
    int number(String key, int fallback) => meta is Map && meta[key] is int ? meta[key] as int : fallback;
    final comments = listOf(response.data?['data'], BookComment.tryParse);

    return CommentPage(
      comments: comments,
      page: number('current_page', page),
      lastPage: number('last_page', page),
      total: number('total', comments.length),
    );
  }

  /// Null when the comment was saved but the answer could not be read.
  Future<BookComment?> add(
    String slug, {
    required String body,
    List<String> photoPaths = const [],
    bool acceptsRules = false,
  }) async {
    final form = FormData.fromMap({
      if (body.isNotEmpty) 'body': body,
      if (acceptsRules) 'accept_rules': '1',
      'photos[]': [for (final path in photoPaths) await MultipartFile.fromFile(path)],
    });
    final response = await guardApi(
      () => _api.post<Map<String, dynamic>>(
        '/books/${Uri.encodeComponent(slug)}/comments',
        data: form,
        // Photos take longer than text on a slow network.
        options: Options(sendTimeout: const Duration(minutes: 2), receiveTimeout: const Duration(seconds: 45)),
      ),
    );
    final data = response.data?['data'];

    return data is Map<String, dynamic> ? BookComment.tryParse(data) : null;
  }

  Future<List<CommentReaction>> react(int id, ReactionType type, {required bool isOn}) async {
    final response = await guardApi(
      () => _api.put<Map<String, dynamic>>('/comments/$id/reactions', data: {'type': type.name, 'is_on': isOn}),
    );

    return listOf(response.data?['data'], CommentReaction.tryParse);
  }

  Future<void> delete(int id) => guardApi(() => _api.delete<void>('/comments/$id'));

  Future<void> report(int id, String reason) =>
      guardApi(() => _api.post<void>('/comments/$id/report', data: {'reason': reason}));

  Future<void> blockAuthor(int userId) => guardApi(() => _api.put<void>('/blocks/$userId'));
}
