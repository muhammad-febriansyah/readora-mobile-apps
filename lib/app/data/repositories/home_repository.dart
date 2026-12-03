import 'package:get/get.dart' show Trans;
import 'package:dio/dio.dart';

import '../../core/utils/reader_clock.dart';
import '../models/home_data.dart';
import '../providers/api_exception.dart';

class HomeRepository {
  const HomeRepository(this._api);

  final Dio _api;

  /// Throws an [ApiException].
  Future<HomeData> load() async {
    final response = await guardApi(
      () => _api.get<Map<String, dynamic>>('/home', queryParameters: {'utc_offset': ReaderClock.utcOffsetMinutes}),
    );
    final data = response.data?['data'];

    if (data is! Map<String, dynamic>) {
      throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);
    }

    return HomeData.fromJson(data);
  }
}
