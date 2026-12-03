import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../../core/utils/paged_controller.dart';
import '../models/ai_tokens.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

/// Every method throws an [ApiException].
class AiTokenRepository {
  const AiTokenRepository(this._api);

  final Dio _api;

  Future<({AiTokenSummary summary, Paged<AiTokenEntry> history})> tokens({int page = 1}) async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/me/ai-tokens', queryParameters: {'page': page}),
    );
    final body = response.data;
    final data = body?['data'];

    if (data is! Map<String, dynamic>) {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }

    return (
      summary: AiTokenSummary.fromJson(data),
      history: Paged.fromBody(body, listOf(data['transactions'], AiTokenEntry.tryParse), page: page),
    );
  }

  Future<List<AiTopUpPackage>> packages() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/ai/top-ups'));

    return listOf(response.data?['data'], AiTopUpPackage.tryParse);
  }
}
