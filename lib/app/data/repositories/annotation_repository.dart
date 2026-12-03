import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/paged_controller.dart';
import '../models/annotation.dart';
import '../models/highlight.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// Notes, highlights, and flashcards. Every method throws an [ApiException].
class AnnotationRepository {
  const AnnotationRepository(this._api);

  final Dio _api;

  Future<Paged<Annotation>> list({int page = 1}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/annotations', queryParameters: {'page': page}),
    );

    return Paged.fromBody(response.data, listOf(response.data?['data'], Annotation.tryParse), page: page);
  }

  /// Every highlight of the reader in one book, in reading order.
  Future<List<Highlight>> highlights(String slug) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/books/${Uri.encodeComponent(slug)}/highlights'),
    );

    return listOf(response.data?['data'], Highlight.tryParse);
  }

  /// Returns its id. The same passage again only gets the new color.
  Future<int> addHighlight(Highlight highlight) async {
    final response = await guardApi(
      () => _api.post<Map<String, dynamic>>(
        '/highlights',
        data: {
          'chapter_id': highlight.chapterId,
          'start_offset': highlight.start,
          'end_offset': highlight.end,
          'color': highlight.color.name,
          'note': ?highlight.note,
        },
      ),
    );
    final data = response.data?['data'];
    final id = data is Map ? data['id'] : null;

    return id is int ? id : throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
  }

  Future<void> updateHighlight(Highlight highlight) => guardApi(
    () =>
        _api.patch<void>('/highlights/${highlight.id}', data: {'color': highlight.color.name, 'note': highlight.note}),
  );

  Future<void> deleteHighlight(int id) => guardApi(() => _api.delete<void>('/highlights/$id'));

  Future<void> addNote({required int bookId, required String body, bool isFromLibbi = false}) => guardApi(
    () =>
        _api.post<void>('/notes', data: {'book_id': bookId, 'body': body, 'source': isFromLibbi ? 'libbi' : 'reader'}),
  );

  Future<void> updateNote(int id, String body) => guardApi(() => _api.patch<void>('/notes/$id', data: {'body': body}));

  Future<void> delete(Annotation annotation) =>
      guardApi(() => _api.delete<void>('/${annotation.isNote ? 'notes' : 'highlights'}/${annotation.id}'));

  Future<Paged<Flashcard>> flashcards({bool onlyDue = false, int page = 1}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/flashcards', queryParameters: {'page': page, if (onlyDue) 'due': 1}),
    );

    return Paged.fromBody(response.data, listOf(response.data?['data'], Flashcard.tryParse), page: page);
  }

  Future<void> addFlashcard({required String front, required String back, int? highlightId}) => guardApi(
    () => _api.post<void>('/flashcards', data: {'front': front, 'back': back, 'highlight_id': ?highlightId}),
  );

  /// From 0 for forgotten to 3 for easy.
  Future<void> review(int id, int rating) =>
      guardApi(() => _api.post<void>('/flashcards/$id/review', data: {'rating': rating}));

  Future<void> deleteFlashcard(int id) => guardApi(() => _api.delete<void>('/flashcards/$id'));
}
