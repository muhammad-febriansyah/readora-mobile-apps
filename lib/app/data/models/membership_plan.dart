import 'home_data.dart';

/// Route argument of the plans page: the book the reader could not finish.
class PlansOpening {
  const PlansOpening({required this.book, this.lockedChapters = 0, this.chaptersCount = 0, this.audioMinutes});

  final BookItem book;
  final int lockedChapters;
  final int chaptersCount;

  /// Null when the book has no audio.
  final int? audioMinutes;
}

/// A membership on sale (`GET /plans`). Paid once, never renewed on its own.
class MembershipPlan {
  const MembershipPlan({
    required this.slug,
    required this.name,
    required this.price,
    required this.seats,
    this.compareAtPrice,
    this.durationDays,
  });

  static MembershipPlan? tryParse(Map<String, dynamic> json) {
    final slug = json['slug'];
    final name = json['name'];
    final price = json['price'];
    final seats = json['seats'];
    final compare = json['compare_at_price'];
    final days = json['duration_days'];

    return slug is String && name is String && price is int && json['currency'] == 'IDR'
        ? MembershipPlan(
            slug: slug,
            name: name,
            price: price,
            seats: seats is int && seats > 0 ? seats : 1,
            compareAtPrice: compare is int && compare > price ? compare : null,
            durationDays: days is int && days > 0 ? days : null,
          )
        : null;
  }

  final String slug;
  final String name;
  final int price;
  final int seats;

  /// Only when it is higher than the price.
  final int? compareAtPrice;

  /// Null for a membership that never ends.
  final int? durationDays;

  int get months => ((durationDays ?? 0) / 30).round();

  int get saving => (compareAtPrice ?? price) - price;

  int get savingPercent => compareAtPrice == null ? 0 : (saving * 100 / compareAtPrice!).round();
}

/// What a plan costs with a coupon.
class CouponPrice {
  const CouponPrice({required this.code, required this.discount, required this.total});

  static CouponPrice? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }

    final code = json['code'];
    final discount = json['discount'];
    final total = json['total'];

    return code is String && discount is int && total is int
        ? CouponPrice(code: code, discount: discount, total: total)
        : null;
  }

  final String code;
  final int discount;
  final int total;
}
