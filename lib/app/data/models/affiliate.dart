import 'home_data.dart';

enum AffiliateState { pending, active, suspended }

/// The affiliate account of the reader (`GET /affiliate`).
class AffiliateAccount {
  const AffiliateAccount({
    required this.code,
    required this.state,
    required this.commissionPercent,
    required this.salesCount,
    required this.totalEarned,
    required this.available,
    required this.pending,
    required this.withdrawn,
    required this.minimumWithdrawal,
    required this.history,
    this.nextReleaseAt,
  });

  static AffiliateAccount? tryParse(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }

    final code = json['code'];
    int number(String key) => json[key] is int ? json[key] as int : 0;
    final sales = listOf(json['sales'], AffiliateEntry.sale);
    final withdrawals = listOf(json['withdrawals'], AffiliateEntry.withdrawal);

    return code is String
        ? AffiliateAccount(
            code: code,
            state:
                AffiliateState.values.where((state) => state.name == json['status']).firstOrNull ??
                AffiliateState.pending,
            commissionPercent: number('commission_percent'),
            salesCount: number('conversions_count'),
            totalEarned: number('total_earned'),
            available: number('available_balance'),
            pending: number('pending_balance'),
            withdrawn: number('withdrawn_total'),
            minimumWithdrawal: number('minimum_withdrawal'),
            nextReleaseAt: DateTime.tryParse('${json['next_release_at']}')?.toLocal(),
            // Sales and payouts together, the latest first.
            history: [...sales, ...withdrawals]..sort((a, b) => b.date.compareTo(a.date)),
          )
        : null;
  }

  final String code;
  final AffiliateState state;
  final int commissionPercent;
  final int salesCount;
  final int totalEarned;

  /// Can be withdrawn now.
  final int available;

  /// Within the refund window, or held while a refund is decided.
  final int pending;
  final int withdrawn;
  final int minimumWithdrawal;

  /// When the next part of [pending] can be withdrawn.
  final DateTime? nextReleaseAt;
  final List<AffiliateEntry> history;

  bool get canWithdraw => state == AffiliateState.active && available >= minimumWithdrawal;
}

/// [onHold] is a sale whose buyer asked for a refund that is not decided yet.
enum AffiliateEntryState { waiting, onHold, available, reversed, processing, paid, rejected }

/// A sale with its commission, or a payout.
class AffiliateEntry {
  const AffiliateEntry({
    required this.isSale,
    required this.title,
    required this.amount,
    required this.state,
    required this.date,
    this.availableAt,
    this.note,
  });

  static AffiliateEntry? sale(Map<String, dynamic> json) {
    final amount = json['commission'];
    final product = json['product'];
    final date = DateTime.tryParse('${json['created_at']}')?.toLocal();

    return amount is int && date != null
        ? AffiliateEntry(
            isSale: true,
            title: product is String ? product : '',
            amount: amount,
            state: switch (json['status']) {
              'waiting' => AffiliateEntryState.waiting,
              'reversed' => AffiliateEntryState.reversed,
              'on_hold' => AffiliateEntryState.onHold,
              _ => AffiliateEntryState.available,
            },
            date: date,
            availableAt: DateTime.tryParse('${json['available_at']}')?.toLocal(),
          )
        : null;
  }

  static AffiliateEntry? withdrawal(Map<String, dynamic> json) {
    final amount = json['amount'];
    final bank = json['bank_name'];
    final note = json['admin_note'];
    final date = DateTime.tryParse('${json['created_at']}')?.toLocal();

    return amount is int && date != null
        ? AffiliateEntry(
            isSale: false,
            title: bank is String ? bank : '',
            amount: amount,
            state: switch (json['status']) {
              'paid' => AffiliateEntryState.paid,
              'rejected' => AffiliateEntryState.rejected,
              _ => AffiliateEntryState.processing,
            },
            date: date,
            note: note is String && note.trim().isNotEmpty ? note : null,
          )
        : null;
  }

  final bool isSale;

  /// The plan that was bought, or the bank of a payout.
  final String title;
  final int amount;
  final AffiliateEntryState state;
  final DateTime date;
  final DateTime? availableAt;

  /// Why an admin refused a payout.
  final String? note;
}
