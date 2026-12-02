import 'package:dio/dio.dart';

import '../models/home_data.dart';
import '../models/library_item.dart';
import '../providers/api_exception.dart';

enum LibraryShelf {
  saved('saved'),
  liked('liked'),
  reading('continue'),
  completed('completed');

  const LibraryShelf(this.path);

  final String path;
}

class LibraryRepository {
  const LibraryRepository(this._api);

  final Dio _api;

  /// Throws an [ApiException].
  Future<LibraryPage> load(LibraryShelf shelf, {int page = 1}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/library/${shelf.path}', queryParameters: {'page': page}),
    );
    final meta = response.data?['meta'];
    int number(String key, int fallback) => meta is Map && meta[key] is int ? meta[key] as int : fallback;
    final items = listOf(response.data?['data'], LibraryItem.tryParse);

    return LibraryPage(
      items: items,
      page: number('current_page', page),
      lastPage: number('last_page', page),
      total: number('total', items.length),
    );
  }
}
