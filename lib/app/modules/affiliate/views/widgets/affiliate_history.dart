import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/utils/rupiah.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/affiliate.dart';

/// Sales and payouts, the latest first. Buyers stay anonymous.
class AffiliateHistory extends StatelessWidget {
  const AffiliateHistory({super.key, required this.entries});

  final List<AffiliateEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionTitle(title: 'Riwayat'.tr),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Penjualan dengan kodemu akan muncul di sini.'.tr,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
            ),
          ),
        for (final (index, entry) in entries.indexed) _Entry(entry: entry, isLast: index == entries.length - 1),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.entry, required this.isLast});

  final AffiliateEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final release = entry.availableAt;
    final (label, variant) = switch (entry.state) {
      AffiliateEntryState.waiting => (
        release == null ? 'Menunggu'.tr : 'Cair @date'.trParams({'date': DateText.dayMonth(release)}),
        AppBadgeVariant.warning,
      ),
      AffiliateEntryState.onHold => ('Ditahan, ada refund'.tr, AppBadgeVariant.warning),
      AffiliateEntryState.available => ('Bisa ditarik'.tr, AppBadgeVariant.success),
      AffiliateEntryState.reversed => ('Dibatalkan, pembeli refund'.tr, AppBadgeVariant.danger),
      AffiliateEntryState.processing => ('Diproses'.tr, AppBadgeVariant.warning),
      AffiliateEntryState.paid => ('Dibayar'.tr, AppBadgeVariant.neutral),
      AffiliateEntryState.rejected => ('Ditolak'.tr, AppBadgeVariant.danger),
    };
    final isCancelled = entry.state == AffiliateEntryState.reversed || entry.state == AffiliateEntryState.rejected;
    final sign = entry.isSale ? '+' : '-';

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.mutedSurface)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(14)),
              child: Icon(entry.isSale ? Iconsax.crown_1 : Iconsax.bank, size: 20, color: AppColors.onAccent),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    entry.isSale
                        ? (entry.title.isEmpty ? 'Penjualan'.tr : entry.title)
                        : 'Penarikan, @bank'.trParams({'bank': entry.title}),
                    style: text.titleSmall,
                  ),
                  Text(
                    (entry.isSale ? 'Terjual @date' : 'Diajukan @date').trParams({
                      'date': DateText.dayMonth(entry.date),
                    }),
                    style: muted,
                  ),
                  if (entry.note case final note?) Text(note, style: muted),
                  // Under the title, where a long status has room to wrap.
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: AppBadge(label: label, variant: variant),
                  ),
                ],
              ),
            ),
            Text(
              '$sign${Rupiah.format(entry.amount)}',
              style: text.titleSmall?.copyWith(
                decoration: isCancelled ? TextDecoration.lineThrough : null,
                color: isCancelled ? AppColors.mutedForeground : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
