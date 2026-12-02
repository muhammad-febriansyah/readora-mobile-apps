import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/payment_order.dart';
import '../providers/api_exception.dart';

/// Orders paid on the SingaPay page. Every method throws an [ApiException].
class CheckoutRepository {
  const CheckoutRepository(this._api);

  final Dio _api;

  /// Reuses an open order of the same plan and price.
  Future<PaymentOrder> orderPlan(String plan, {String? coupon, String? referral}) => _order(
    () => _api.post<Map<String, dynamic>>('/orders', data: {'plan': plan, 'coupon': ?coupon, 'referral': ?referral}),
  );

  Future<PaymentOrder> orderTokens(String package) =>
      _order(() => _api.post<Map<String, dynamic>>('/ai/top-ups/orders', data: {'package': package}));

  Future<PaymentOrder> order(int id) => _order(() => _api.get<Map<String, dynamic>>('/orders/$id'));

  Future<PaymentOrder> _order(Future<Response<Map<String, dynamic>>> Function() request) async {
    final response = await guardApi(request);

    return PaymentOrder.tryParse(response.data?['data']) ??
        (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }
}
