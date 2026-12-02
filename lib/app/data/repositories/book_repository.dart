import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/paged_controller.dart';
import '../models/book_detail.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

class BookPage {
  const BookPage({required this.books, required this.page, required this.lastPage, required this.total});

  final List<BookItem> books;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}

class BookRepository {
  const BookRepository(this._api);

  final Dio _api;

  /// Searches titles and authors. [isTyping] keeps half-typed words out of the
  /// search report of the admin. Throws an [ApiException].
  Future<BookPage> search(String query, {int page = 1, bool isTyping = false}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>(
        '/books',
        queryParameters: {'search': query, 'sort': 'popular', 'page': page, 'per_page': 20, if (isTyping) 'typing': 1},
      ),
    );
    final data = response.data?['data'];
    final meta = response.data?['meta'];
    int number(String key, int fallback) => meta is Map && meta[key] is int ? meta[key] as int : fallback;

    final books = [
      if (data is List)
        for (final item in data)
          if (item is Map<String, dynamic>) ?BookItem.tryParse(item),
    ];

    return BookPage(
      books: books,
      page: number('current_page', page),
      lastPage: number('last_page', page),
      total: number('total', books.length),
    );
  }

  /// Throws an [ApiException].
  Future<Paged<BookItem>> list({
    required String sort,
    int page = 1,
    int? categoryId,
    int? subCategoryId,
    String? author,
    String? access,
    bool hasAudio = false,
  }) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>(
        '/books',
        queryParameters: {
          'sort': sort,
          'page': page,
          'per_page': 20,
          'category': ?categoryId,
          'sub_category': ?subCategoryId,
          'author': ?author,
          'access': ?access,
          if (hasAudio) 'audio': 1,
        },
      ),
    );

    return Paged.fromBody(response.data, listOf(response.data?['data'], BookItem.tryParse), page: page);
  }

  /// Throws an [ApiException].
  Future<BookDetail> detail(String slug) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/books/${Uri.encodeComponent(slug)}'));
    final data = response.data?['data'];

    if (data is! Map<String, dynamic>) {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }

    try {
      return BookDetail.fromJson(data);
    } on FormatException {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }
  }

  /// Throws an [ApiException].
  Future<void> setSaved(String slug, {required bool isSaved}) {
    final path = '/library/saved/${Uri.encodeComponent(slug)}';

    return guardApi(() => isSaved ? _api.put<void>(path) : _api.delete<void>(path));
  }

  /// Returns how many readers love the book now. Throws an [ApiException].
  Future<int> setLiked(String slug, {required bool isLiked}) async {
    final path = '/books/${Uri.encodeComponent(slug)}/like';
    final response = await guardApi(
      () => isLiked ? _api.put<Map<String, dynamic>>(path) : _api.delete<Map<String, dynamic>>(path),
    );
    final data = response.data?['data'];
    final count = data is Map ? data['likes_count'] : null;

    return count is int ? count : 0;
  }
}
