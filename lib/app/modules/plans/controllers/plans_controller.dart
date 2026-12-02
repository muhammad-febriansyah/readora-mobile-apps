import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/membership_plan.dart';
import '../../../data/models/payment_order.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/plan_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';

class PlansController extends GetxController {
  PlansController(this._repository, this.auth, this._language, {this.opening});

  final PlanRepository _repository;
  final AuthService auth;
  final LanguageService _language;

  /// The book the reader wanted to go on with.
  final PlansOpening? opening;
  late final Worker _languageWorker;

  /// Null until the first successful load.
  final plans = Rxn<List<MembershipPlan>>();
  final error = RxnString();
  final index = 0.obs;

  /// The coupon of each plan, since the discount depends on the price.
  final coupons = <String, CouponPrice>{}.obs;

  /// Made once the plans are known, so it can start at the best offer.
  PageController? pages;

  MembershipPlan? get plan => plans.value?.elementAtOrNull(index.value);

  CouponPrice? get coupon => coupons[plan?.slug];

  int get total => coupon?.total ?? plan?.price ?? 0;

  bool get isMember => auth.user.value?.membershipName != null;

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(_language.current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    pages?.dispose();
    super.onClose();
  }

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && plans.value == null) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final message = await _fetch();

    if (message != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetch() async {
    try {
      final loaded = await _repository.plans();

      if (isClosed) {
        return null;
      }

      if (pages == null) {
        final best = loaded.fold<int>(0, (best, plan) => plan.savingPercent > best ? plan.savingPercent : best);
        index.value = best == 0 ? 0 : loaded.indexWhere((plan) => plan.savingPercent == best);
        pages = PageController(initialPage: index.value, viewportFraction: 0.82);
      } else if (index.value >= loaded.length) {
        index.value = 0;
      }

      plans.value = loaded;

      return null;
    } on ApiException catch (exception) {
      return isClosed ? null : exception.message;
    }
  }

  void show(int value) => index.value = value;

  /// The message of the server when it refuses the code.
  Future<String?> applyCoupon(String code) async {
    final chosen = plan;

    if (chosen == null) {
      return null;
    }

    try {
      final price = await _repository.checkCoupon(chosen.slug, code);

      if (!isClosed) {
        coupons[chosen.slug] = price;
      }

      return null;
    } on ApiException catch (exception) {
      return exception.fieldErrors['coupon'] ?? exception.message;
    }
  }

  void removeCoupon() => coupons.remove(plan?.slug);

  /// The coupon goes along, so it is not asked again.
  Future<void> checkout() async {
    final chosen = plan;

    if (chosen != null) {
      await Get.toNamed<void>(
        AppLinks.checkout(chosen.slug),
        arguments: CheckoutOpening(plan: chosen, coupon: coupon),
      );
    }
  }

  void openMembership() => Get.offNamed<void>(Routes.SEATS);
}
