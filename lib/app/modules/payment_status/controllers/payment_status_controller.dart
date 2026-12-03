import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/payment_page.dart';
import '../../../data/models/payment_order.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../../../routes/app_pages.dart';

/// SingaPay does not send the reader back, so the order is checked whenever
/// the app is in front, and every few seconds while it waits.
class PaymentStatusController extends GetxController {
  PaymentStatusController(this.id, this._repository, this._auth, {PaymentOrder? initial}) : order = Rxn(initial);

  static const _pollEvery = Duration(seconds: 6);

  final int id;
  final CheckoutRepository _repository;
  final AuthService _auth;

  final Rxn<PaymentOrder> order;
  final error = RxnString();
  final isChecking = false.obs;

  /// Ticks every second for the countdown.
  final now = DateTime.now().obs;

  late final AppLifecycleListener _lifecycle;
  Timer? _clock;
  Timer? _poll;
  bool _hasChecked = false;
  bool _isRequesting = false;

  /// SingaPay may already cover the app when this page opens.
  bool _isInFront = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  bool get isPending => order.value?.status == PaymentOrderStatus.pending;

  /// Time left to pay, never below zero.
  Duration get timeLeft {
    final expiresAt = order.value?.expiresAt;
    final left = expiresAt?.difference(now.value) ?? Duration.zero;

    return left.isNegative ? Duration.zero : left;
  }

  @override
  void onInit() {
    super.onInit();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _isInFront = true;
        unawaited(check());
      },
      onHide: () => _isInFront = false,
    );
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => now.value = DateTime.now());
    _poll = Timer.periodic(_pollEvery, (_) {
      if (_isInFront && isPending) {
        unawaited(check(isQuiet: true));
      }
    });
    unawaited(check());
  }

  @override
  void onClose() {
    _lifecycle.dispose();
    _clock?.cancel();
    _poll?.cancel();
    super.onClose();
  }

  Future<void> check({bool isQuiet = false}) async {
    // A tap during a quiet poll still shows the spinner, but never starts a second request.
    if (!isQuiet) {
      isChecking.value = true;
    }

    if (_isRequesting) {
      return;
    }

    _isRequesting = true;

    try {
      final loaded = await _repository.order(id);

      if (isClosed) {
        return;
      }

      // A free order is paid before this page opens, so the first check counts too.
      final wasPaid = _hasChecked && order.value?.status == PaymentOrderStatus.paid;
      final wasPending = order.value?.status == PaymentOrderStatus.pending;
      _hasChecked = true;
      order.value = loaded;
      error.value = null;

      // On an iPhone the SingaPay page stays open over this one while the app keeps checking,
      // so it closes as soon as the order is settled. Android brings the app back by itself.
      if (wasPending && loaded.status != PaymentOrderStatus.pending && Platform.isIOS) {
        unawaited(closeInAppWebView());
      }

      if (loaded.status == PaymentOrderStatus.paid && !wasPaid) {
        // The membership shows everywhere at once.
        unawaited(_auth.refreshUser());
      }
    } on ApiException catch (exception) {
      if (!isClosed && order.value == null) {
        error.value = exception.message;
      }
    } finally {
      _isRequesting = false;

      if (!isClosed) {
        isChecking.value = false;
      }
    }
  }

  Future<void> openPayment() async {
    final url = order.value?.paymentUrl;

    if (url != null) {
      await PaymentPage.open(url);
    }
  }

  void startReading() => Get.offAllNamed<void>(Routes.MAIN);

  void openOrders() => _replaceWith(Routes.ORDERS);

  /// Back to where the reader chose what to buy.
  void tryAgain() => _replaceWith(order.value?.isTopUp ?? false ? Routes.AI_TOKENS : Routes.PLANS);

  /// Returns to that page when it is already open behind, so it never shows twice.
  void _replaceWith(String route) {
    var isOpen = false;
    Get.until((page) {
      isOpen = page.settings.name == route;

      return isOpen || page.isFirst;
    });

    if (!isOpen) {
      Get.toNamed<void>(route);
    }
  }

  void close() => Get.back<void>();

  void openHelp() => Get.toNamed<void>(Routes.FAQ);

  /// When the new membership ends, from the account loaded after payment.
  DateTime? get membershipEndsAt => _auth.user.value?.membershipEndsAt;
}
