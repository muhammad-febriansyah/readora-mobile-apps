import 'home_data.dart';

/// What the profile tab and the membership page show (`GET /me/overview`).
class AccountOverview {
  const AccountOverview({
    required this.streakDays,
    required this.completedCount,
    required this.monthSeconds,
    required this.interestsCount,
    this.highlightsCount = 0,
    required this.unreadNotifications,
    this.membership,
    this.priceFrom,
    this.lastOrder,
  });

  factory AccountOverview.fromJson(Map<String, dynamic> json) {
    int number(String key) => json[key] is int ? json[key] as int : 0;
    final membership = json['membership'];
    final order = json['last_order'];
    final price = json['price_from'];

    return AccountOverview(
      streakDays: number('streak_days'),
      completedCount: number('completed_count'),
      monthSeconds: number('month_seconds'),
      interestsCount: number('interests_count'),
      highlightsCount: number('highlights_count'),
      unreadNotifications: number('unread_notifications'),
      membership: membership is Map<String, dynamic> ? MembershipInfo.tryParse(membership) : null,
      priceFrom: price is int ? price : null,
      lastOrder: order is Map<String, dynamic> ? LastOrder.tryParse(order) : null,
    );
  }

  final int streakDays;
  final int completedCount;
  final int monthSeconds;
  final int interestsCount;
  final int highlightsCount;
  final int unreadNotifications;

  /// Null for readers without a membership.
  final MembershipInfo? membership;

  /// The cheapest plan, for those who can still subscribe.
  final int? priceFrom;
  final LastOrder? lastOrder;
}

class MembershipInfo {
  const MembershipInfo({required this.plan, required this.seats, required this.isOwner, this.endsAt, this.sharedBy});

  static MembershipInfo? tryParse(Map<String, dynamic> json) {
    final plan = json['plan'];
    final seats = json['seats'];
    final sharedBy = json['shared_by'];

    return plan is String
        ? MembershipInfo(
            plan: plan,
            seats: seats is int ? seats : 1,
            isOwner: json['is_owner'] == true,
            endsAt: DateTime.tryParse('${json['ends_at']}')?.toLocal(),
            sharedBy: sharedBy is String ? sharedBy : null,
          )
        : null;
  }

  final String plan;
  final int seats;
  final bool isOwner;

  /// Null for a membership that never ends.
  final DateTime? endsAt;

  /// Whose plan it is, when someone else pays.
  final String? sharedBy;
}

class LastOrder {
  const LastOrder({
    required this.id,
    required this.plan,
    required this.total,
    this.paidAt,
    this.refundStatus,
    this.refundableUntil,
  });

  static LastOrder? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final plan = json['plan'];
    final total = json['total'];
    final refund = json['refund_status'];

    return id is int && plan is String && total is int
        ? LastOrder(
            id: id,
            plan: plan,
            total: total,
            paidAt: DateTime.tryParse('${json['paid_at']}')?.toLocal(),
            refundStatus: refund is String ? refund : null,
            refundableUntil: DateTime.tryParse('${json['refundable_until']}')?.toLocal(),
          )
        : null;
  }

  final int id;
  final String plan;
  final int total;
  final DateTime? paidAt;
  final String? refundStatus;

  /// Null when a refund is no longer possible or was already asked for.
  final DateTime? refundableUntil;
}

/// Who shares a plan (`GET /me/seats`).
class SeatPlan {
  const SeatPlan({required this.seats, required this.members, required this.invites});

  static SeatPlan? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }

    final seats = json['seats'];

    return SeatPlan(
      seats: seats is int ? seats : 1,
      members: listOf(json['members'], (item) {
        final id = item['id'];
        final name = item['name'];

        return id is int && name is String ? (id: id, name: name) : null;
      }),
      invites: listOf(json['invites'], (item) {
        final id = item['id'];
        final code = item['code'];

        return id is int && code is String ? (id: id, code: code) : null;
      }),
    );
  }

  final int seats;
  final List<({int id, String name})> members;
  final List<({int id, String code})> invites;

  /// The owner, everyone who joined, and the open invitations.
  int get taken => 1 + members.length + invites.length;

  bool get hasRoom => taken < seats;
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.number,
    required this.name,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.status,
    this.refundStatus,
    this.paidAt,
    this.createdAt,
  });

  static OrderItem? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final number = json['order_number'];
    final total = json['total'];
    final status = json['status'];
    final refund = json['refund_status'];
    // Top-ups of Libbi have no plan.
    final product = json['plan'] ?? json['top_up'];
    final name = product is Map ? product['name'] : null;
    int amount(String key) => json[key] is int ? json[key] as int : 0;

    return id is int && number is String && total is int && status is String
        ? OrderItem(
            id: id,
            number: number,
            name: name is String ? name : number,
            subtotal: amount('subtotal'),
            discount: amount('discount'),
            total: total,
            status: status,
            refundStatus: refund is String ? refund : null,
            paidAt: DateTime.tryParse('${json['paid_at']}')?.toLocal(),
            createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
          )
        : null;
  }

  final int id;
  final String number;
  final String name;
  final int subtotal;
  final int discount;
  final int total;
  final String status;
  final String? refundStatus;
  final DateTime? paidAt;
  final DateTime? createdAt;
}

class LeaderboardRow {
  const LeaderboardRow({required this.rank, required this.name, required this.count, required this.isMe});

  static LeaderboardRow? tryParse(Map<String, dynamic> json) {
    final rank = json['rank'];
    final name = json['name'];
    final count = json['finished_count'];

    return rank is int && name is String && count is int
        ? LeaderboardRow(rank: rank, name: name, count: count, isMe: json['is_me'] == true)
        : null;
  }

  final int rank;
  final String name;
  final int count;
  final bool isMe;
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.linkUrl,
    this.publishedAt,
  });

  static NotificationItem? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    final link = json['link_url'];

    return id is int && title is String
        ? NotificationItem(
            id: id,
            title: title,
            body: body is String ? body : '',
            isRead: json['is_read'] == true,
            linkUrl: link is String ? link : null,
            publishedAt: DateTime.tryParse('${json['published_at']}')?.toLocal(),
          )
        : null;
  }

  final int id;
  final String title;
  final String body;
  final bool isRead;
  final String? linkUrl;
  final DateTime? publishedAt;

  /// Null unless it leads to a book page of the web app.
  String? get bookSlug => HomeBanner(title: title, linkUrl: linkUrl).bookSlug;

  NotificationItem asRead() =>
      NotificationItem(id: id, title: title, body: body, isRead: true, linkUrl: linkUrl, publishedAt: publishedAt);
}

class FaqItem {
  const FaqItem({required this.id, required this.question, required this.answer, this.category});

  static FaqItem? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final question = json['question'];
    final answer = json['answer'];
    final category = json['category'];

    return id is int && question is String && answer is String
        ? FaqItem(id: id, question: question, answer: answer, category: category is String ? category : null)
        : null;
  }

  final int id;
  final String question;
  final String answer;

  /// Such as `general` or `membership`. Null from older servers.
  final String? category;
}

class BlockedUser {
  const BlockedUser({required this.id, required this.name, this.avatarUrl});

  static BlockedUser? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final avatar = json['avatar_url'];

    return id is int && name is String
        ? BlockedUser(id: id, name: name, avatarUrl: avatar is String ? avatar : null)
        : null;
  }

  final int id;
  final String name;
  final String? avatarUrl;
}
