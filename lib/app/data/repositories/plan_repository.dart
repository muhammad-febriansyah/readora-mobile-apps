import 'package:dio/dio.dart';
import 'package:get/get.dart' show Trans;

import '../models/home_data.dart';
import '../models/membership_plan.dart';
import '../providers/api_exception.dart';

/// Memberships on sale. Every method throws an [ApiException].
class PlanRepository {
  const PlanRepository(this._api);

  final Dio _api;

  Future<List<MembershipPlan>> plans() async {
    final response = await guardApi(() => _api.get<Map<String, dynamic>>('/plans'));

    return listOf(response.data?['data'], MembershipPlan.tryParse);
  }

  Future<CouponPrice> checkCoupon(String plan, String code) async {
    final response = await guardApi(
      () => _api.post<Map<String, dynamic>>('/coupons/check', data: {'plan': plan, 'coupon': code}),
    );

    return CouponPrice.tryParse(response.data?['data']) ??
        (throw ApiException('Jawaban server tidak lengkap. Coba lagi nanti.'.tr));
  }
}
