import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/deep_dive.dart';
import '../providers/api_exception.dart';

/// Every method throws an [ApiException]. A 403 means it is for members only.
class DeepDiveRepository {
  const DeepDiveRepository(this._api);

  final Dio _api;

  Future<DeepDive> show(String slug) => _read(() => _api.get<Map<String, dynamic>>(_path(slug)));

  String _path(String slug) => '/books/${Uri.encodeComponent(slug)}/deep-dive';

  Future<DeepDive> _read(Future<Response<Map<String, dynamic>>> Function() request) async {
    final response = await guardApi(request);

    return DeepDive.tryParse(response.data?['data'], untitled: 'Pengantar'.tr) ??
        (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }
}
