import 'membership_plan.dart';

enum PaymentOrderStatus { pending, paid, expired, failed, refunded }

/// Route argument of the checkout page.
class CheckoutOpening {
  const CheckoutOpening({required this.plan, this.coupon});

  final MembershipPlan plan;
  final CouponPrice? coupon;
}

/// An order with its payment page (`POST /orders`, `GET /orders/{id}`).
class PaymentOrder {
  const PaymentOrder({
    required this.id,
    required this.number,
    required this.name,
    required this.isTopUp,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.status,
    this.planSlug,
    this.tokens,
    this.paymentUrl,
    this.expiresAt,
    this.paidAt,
  });

  static PaymentOrder? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }

    final id = json['id'];
    final number = json['order_number'];
    final total = json['total'];
    final plan = json['plan'];
    final topUp = json['top_up'];
    final product = plan is Map ? plan : (topUp is Map ? topUp : null);
    final name = product?['name'];
    final url = json['payment_url'];
    final status = PaymentOrderStatus.values.where((value) => value.name == json['status']).firstOrNull;
    int amount(String key) => json[key] is int ? json[key] as int : 0;

    return id is int && number is String && total is int && status != null
        ? PaymentOrder(
            id: id,
            number: number,
            name: name is String ? name : number,
            isTopUp: json['type'] == 'ai_top_up',
            subtotal: amount('subtotal'),
            discount: amount('discount'),
            total: total,
            status: status,
            planSlug: plan is Map && plan['slug'] is String ? plan['slug'] as String : null,
            tokens: topUp is Map && topUp['tokens'] is int ? topUp['tokens'] as int : null,
            paymentUrl: url is String && url.isNotEmpty ? url : null,
            expiresAt: DateTime.tryParse('${json['expires_at']}')?.toLocal(),
            paidAt: DateTime.tryParse('${json['paid_at']}')?.toLocal(),
          )
        : null;
  }

  final int id;
  final String number;

  /// The plan or the token package.
  final String name;
  final bool isTopUp;
  final int subtotal;
  final int discount;
  final int total;
  final PaymentOrderStatus status;
  final String? planSlug;
  final int? tokens;

  /// Only while the order waits for payment.
  final String? paymentUrl;
  final DateTime? expiresAt;
  final DateTime? paidAt;
}
