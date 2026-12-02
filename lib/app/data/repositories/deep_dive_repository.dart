import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/deep_dive.dart';
import '../providers/api_exception.dart';

/// Every method throws an [ApiException]. A 402 means it is still locked.
class DeepDiveRepository {
  const DeepDiveRepository(this._api);

  final Dio _api;

  Future<DeepDive> show(String slug) => _read(() => _api.get<Map<String, dynamic>>(_path(slug)));

  /// Spends the tokens once. Opening it later is free.
  Future<DeepDive> unlock(String slug) => _read(() => _api.post<Map<String, dynamic>>('${_path(slug)}/unlock'));

  String _path(String slug) => '/books/${Uri.encodeComponent(slug)}/deep-dive';

  Future<DeepDive> _read(Future<Response<Map<String, dynamic>>> Function() request) async {
    final response = await guardApi(request);

    return DeepDive.tryParse(response.data?['data'], untitled: 'Pengantar'.tr) ??
        (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }
}
