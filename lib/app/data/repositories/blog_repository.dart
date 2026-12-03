import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/paged_controller.dart';
import '../models/blog.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// Every method throws an [ApiException].
class BlogRepository {
  const BlogRepository(this._api);

  final Dio _api;

  Future<Paged<BlogPost>> posts({int page = 1}) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/blog', queryParameters: {'page': page}));
    final body = response.data;

    return Paged.fromBody(body, listOf(body?['data'], BlogPost.tryParse), page: page);
  }

  Future<BlogArticle> article(String slug) async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/blog/${Uri.encodeComponent(slug)}'));

    return BlogArticle.tryParse(response.data?['data']) ??
        (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }
}
