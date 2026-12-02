/// The reader's Libbi tokens and free messages (`GET /me/ai-tokens`).
class AiTokenSummary {
  const AiTokenSummary({
    required this.balance,
    required this.dailyLimit,
    required this.remainingToday,
    required this.messageCost,
    this.deepDiveCost = 0,
  });

  factory AiTokenSummary.fromJson(Map<String, dynamic> json) {
    int number(Object? value) => value is int ? value : 0;
    final costs = json['token_costs'];

    return AiTokenSummary(
      balance: number(json['balance']),
      dailyLimit: number(json['daily_limit']),
      remainingToday: number(json['remaining_today']),
      messageCost: number(costs is Map ? costs['assistant_message'] : null),
      deepDiveCost: number(costs is Map ? costs['deep_dive'] : null),
    );
  }

  final int balance;
  final int dailyLimit;
  final int remainingToday;

  /// Zero when messages cannot be paid with tokens.
  final int messageCost;

  /// What opening one Deep Dive takes. Zero opens it for free.
  final int deepDiveCost;

  /// Messages the tokens pay for once the free ones are used.
  int get paidMessages => messageCost > 0 ? balance ~/ messageCost : 0;
}

enum AiTokenEntryType { purchase, usage, usageReturn, refundHold, refundRelease }

/// One change of the balance.
class AiTokenEntry {
  const AiTokenEntry({required this.id, required this.type, required this.amount, required this.createdAt});

  static AiTokenEntry? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final amount = json['amount'];
    final type = switch (json['type']) {
      'purchase' => AiTokenEntryType.purchase,
      'usage' => AiTokenEntryType.usage,
      'usage_return' => AiTokenEntryType.usageReturn,
      'refund_hold' => AiTokenEntryType.refundHold,
      'refund_release' => AiTokenEntryType.refundRelease,
      _ => null,
    };

    return id is int && amount is int && type != null
        ? AiTokenEntry(
            id: id,
            type: type,
            amount: amount,
            createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
          )
        : null;
  }

  final int id;
  final AiTokenEntryType type;

  /// Negative when tokens were taken.
  final int amount;
  final DateTime? createdAt;
}

/// Tokens that can be bought (`GET /ai/top-ups`).
class AiTopUpPackage {
  const AiTopUpPackage({
    required this.slug,
    required this.name,
    required this.tokens,
    required this.price,
    this.description,
    this.compareAtPrice,
  });

  static AiTopUpPackage? tryParse(Map<String, dynamic> json) {
    final slug = json['slug'];
    final name = json['name'];
    final tokens = json['tokens'];
    final price = json['price'];
    final description = json['description'];
    final compare = json['compare_at_price'];

    return slug is String && name is String && tokens is int && price is int
        ? AiTopUpPackage(
            slug: slug,
            name: name,
            tokens: tokens,
            price: price,
            description: description is String && description.trim().isNotEmpty ? description.trim() : null,
            compareAtPrice: compare is int && compare > price ? compare : null,
          )
        : null;
  }

  final String slug;
  final String name;
  final int tokens;
  final int price;
  final String? description;
  final int? compareAtPrice;
}
