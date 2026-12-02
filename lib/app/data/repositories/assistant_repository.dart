import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/home_data.dart';
import '../models/libbi.dart';
import '../providers/api_exception.dart';

/// Libbi. Every method throws an [ApiException].
class AssistantRepository {
  const AssistantRepository(this._api);

  /// An answer takes the model up to a minute.
  static const _answerTimeout = Duration(seconds: 75);

  final Dio _api;

  static ApiException get _incomplete => ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);

  Future<LibbiStatus> status() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/assistant'));
    final data = response.data?['data'];
    final usage = LibbiUsage.tryParse(data);

    return usage == null
        ? throw _incomplete
        : LibbiStatus(isAvailable: data is Map && data['available'] == true, usage: usage);
  }

  Future<List<LibbiRoomItem>> rooms() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/assistant/conversations'));

    return listOf(response.data?['data'], LibbiRoomItem.tryParse);
  }

  /// The room of a book, also before its first message.
  Future<LibbiRoom> bookRoom(String slug) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/assistant/rooms/${Uri.encodeComponent(slug)}'),
    );
    final data = response.data?['data'];
    final bookJson = data is Map ? data['book'] : null;

    if (data is! Map<String, dynamic> || bookJson is! Map<String, dynamic>) {
      throw _incomplete;
    }

    final id = data['conversation_id'];

    return LibbiRoom(
      conversationId: id is int ? id : null,
      book: BookItem.tryParse(bookJson),
      color: parseHexColor(bookJson['cover_color']),
      chapters: listOf(data['chapters'], LibbiChapter.tryParse),
      messages: listOf(data['messages'], LibbiMessage.tryParse),
    );
  }

  /// A chat that is not about one book.
  Future<LibbiRoom> chat(int id) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/assistant/conversations/$id'));
    final data = response.data?['data'];

    return data is Map
        ? LibbiRoom(conversationId: id, messages: listOf(data['messages'], LibbiMessage.tryParse))
        : throw _incomplete;
  }

  Future<({int conversationId, LibbiMessage message, LibbiUsage? usage})> send(
    String text, {
    required LibbiMode mode,
    int? conversationId,
    String? bookSlug,
    int? chapterId,
  }) async {
    final response = await guardApi(
      () => _api.post<Map<String, dynamic>>(
        '/assistant/messages',
        data: {
          'message': text,
          'mode': mode.name,
          'conversation_id': ?conversationId,
          if (conversationId == null) 'book': ?bookSlug,
          'chapter_id': ?chapterId,
        },
        options: Options(receiveTimeout: _answerTimeout),
      ),
    );
    final data = response.data?['data'];
    final id = data is Map ? data['conversation_id'] : null;
    final messageJson = data is Map ? data['message'] : null;
    final message = messageJson is Map<String, dynamic> ? LibbiMessage.tryParse(messageJson) : null;

    return id is int && message != null
        ? (conversationId: id, message: message, usage: LibbiUsage.tryParse((data as Map)['usage']))
        : throw _incomplete;
  }

  Future<void> report(int messageId, {required String reason, String? note}) =>
      guardApi(() => _api.post<void>('/assistant/messages/$messageId/report', data: {'reason': reason, 'note': ?note}));

  Future<void> delete(int conversationId) =>
      guardApi(() => _api.delete<void>('/assistant/conversations/$conversationId'));
}
