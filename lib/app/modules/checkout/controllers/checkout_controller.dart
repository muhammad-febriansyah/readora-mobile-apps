import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/payment_page.dart';
import '../../../data/models/membership_plan.dart';
import '../../../data/models/payment_order.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../../../data/repositories/plan_repository.dart';
import '../../../routes/app_links.dart';

class CheckoutController extends GetxController {
  CheckoutController(this.slug, this._checkout, this._plans, {CheckoutOpening? opening})
    : plan = Rxn(opening?.plan),
      coupon = Rxn(opening?.coupon);

  final String slug;
  final CheckoutRepository _checkout;
  final PlanRepository _plans;

  final Rxn<MembershipPlan> plan;
  final Rxn<CouponPrice> coupon;

  /// An affiliate code. The server checks it when the order is made.
  final referral = RxnString();
  final error = RxnString();
  final isPaying = false.obs;

  int get total => coupon.value?.total ?? plan.value?.price ?? 0;

  @override
  void onInit() {
    super.onInit();

    if (plan.value == null) {
      load();
    }
  }

  /// Opened from a link, without the plan.
  Future<void> load() async {
    error.value = null;

    try {
      final found = (await _plans.plans()).where((item) => item.slug == slug).firstOrNull;

      if (!isClosed) {
        plan.value = found;
        error.value = found == null ? 'Paket ini tidak tersedia.'.tr : null;
      }
    } on ApiException catch (exception) {
      if (!isClosed) {
        error.value = exception.message;
      }
    }
  }

  /// The message of the server when it refuses the code.
  Future<String?> applyCoupon(String code) async {
    final chosen = plan.value;

    if (chosen == null) {
      return null;
    }

    try {
      final price = await _plans.checkCoupon(chosen.slug, code);

      if (!isClosed) {
        coupon.value = price;
      }

      return null;
    } on ApiException catch (exception) {
      return exception.fieldErrors['coupon'] ?? exception.message;
    }
  }

  void removeCoupon() => coupon.value = null;

  /// Checked with the order, so this only keeps it.
  Future<String?> applyReferral(String code) async {
    referral.value = code.trim().toUpperCase();

    return null;
  }

  void removeReferral() => referral.value = null;

  Future<void> pay() async {
    final chosen = plan.value;

    if (chosen == null || isPaying.value) {
      return;
    }

    isPaying.value = true;
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      final order = await _checkout.orderPlan(chosen.slug, coupon: coupon.value?.code, referral: referral.value);
      final url = order.paymentUrl;

      if (url != null) {
        await PaymentPage.open(url);
      }

      // The status page checks again when the reader returns from SingaPay.
      await Get.offNamed<void>(AppLinks.paymentStatus(order.id), arguments: order);
    } on ApiException catch (exception) {
      if (isClosed) {
        return;
      }

      final errors = exception.fieldErrors;

      if (errors['coupon'] case final message?) {
        coupon.value = null;
        AppToast.error('Kupon dilepas'.tr, message: message);
      } else if (errors['referral'] case final message?) {
        referral.value = null;
        AppToast.error('Kode afiliasi dilepas'.tr, message: message);
      } else {
        AppToast.error('Pembayaran belum bisa dimulai'.tr, message: errors['plan'] ?? exception.message);
      }
    } finally {
      if (!isClosed) {
        isPaying.value = false;
      }
    }
  }
}
