import 'package:dio/dio.dart';

import '../models/book_category.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// The categories a reader can pick and the ones already picked. Every method
/// throws an [ApiException].
class InterestRepository {
  const InterestRepository(this._api);

  /// The most the server accepts.
  static const maxInterests = 20;

  final Dio _api;

  Future<List<BookCategory>> categories() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/categories'));
    final data = response.data?['data'];

    return [
      if (data is List)
        for (final item in data) ?BookCategory.tryParse(item),
    ];
  }

  Future<Set<int>> selectedIds() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/me/interests'));
    final data = response.data?['data'];

    return data is List ? data.whereType<int>().toSet() : {};
  }

  /// Popular books from [categoryIds], taking turns between them.
  Future<List<BookItem>> preview(Iterable<int> categoryIds) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>(
        '/me/interests/preview',
        queryParameters: {'category_ids[]': categoryIds.toList()},
      ),
    );

    return listOf(response.data?['data'], BookItem.tryParse);
  }

  Future<void> save(Set<int> categoryIds) =>
      guardApi(() => _api.put<void>('/me/interests', data: {'category_ids': categoryIds.toList()}));
}
