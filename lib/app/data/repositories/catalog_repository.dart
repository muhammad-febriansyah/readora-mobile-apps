import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/paged_controller.dart';
import '../models/explore_data.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// Topics and authors. Every method throws an [ApiException].
class CatalogRepository {
  const CatalogRepository(this._api);

  final Dio _api;

  Future<ExploreData> explore() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/explore'));
    final data = response.data?['data'];

    if (data is! Map<String, dynamic>) {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }

    return ExploreData.fromJson(data);
  }

  Future<List<Topic>> topics() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/categories'));

    return listOf(response.data?['data'], Topic.tryParse);
  }

  Future<Paged<AuthorItem>> authors({String search = '', int page = 1}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>(
        '/authors',
        queryParameters: {'page': page, if (search.isNotEmpty) 'search': search},
      ),
    );

    return Paged.fromBody(response.data, listOf(response.data?['data'], AuthorItem.tryParse), page: page);
  }

  Future<AuthorItem> author(String slug) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/authors/${Uri.encodeComponent(slug)}'));
    final data = response.data?['data'];
    final author = data is Map<String, dynamic> ? AuthorItem.tryParse(data) : null;

    return author ?? (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }
}
