import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/affiliate.dart';
import '../providers/api_exception.dart';

/// Every method throws an [ApiException].
class AffiliateRepository {
  const AffiliateRepository(this._api);

  final Dio _api;

  static ApiException get _incomplete => ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr);

  /// Null until the reader has applied.
  Future<AffiliateAccount?> account() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/affiliate'));
    final data = response.data?['data'];

    return data == null ? null : AffiliateAccount.tryParse(data) ?? (throw _incomplete);
  }

  Future<AffiliateAccount> apply() async {
    final response = await guardApi(() => _api.post<Map<String, dynamic>>('/affiliate', data: {'accept_terms': true}));

    return AffiliateAccount.tryParse(response.data?['data']) ?? (throw _incomplete);
  }

  /// The account number is sent once and never kept on the phone.
  Future<void> withdraw({
    required int amount,
    required String bank,
    required String accountNumber,
    required String holder,
  }) => guardApi(
    () => _api.post<void>(
      '/affiliate/withdrawals',
      data: {'amount': amount, 'bank_name': bank, 'account_number': accountNumber, 'account_holder': holder},
    ),
  );
}
