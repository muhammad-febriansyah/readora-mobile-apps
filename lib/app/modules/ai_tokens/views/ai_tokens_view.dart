import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/ai_tokens.dart';
import '../controllers/ai_tokens_controller.dart';
import 'widgets/top_up_sheet.dart';

/// Today's free messages first, the tokens as what comes after them.
class AiTokensView extends GetView<AiTokensController> {
  const AiTokensView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      greenHeight: 170,
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AppPageBar(title: 'Token Libbi'.tr),
      ),
      children: [
        Obx(() {
          final list = controller.list.value;
          final summary = controller.summary.value;
          final error = controller.error.value;

          if (list == null || summary == null) {
            return AppPageCard(
              minHeight: 360,
              child: error == null ? const AppLoadingMore() : AppLoadError(message: error, onRetry: controller.load),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageCard(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                child: _Allowance(summary: summary, onTopUp: () => TopUpSheet.show(controller)),
              ),
              AppPageCard(
                top: 12,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSectionTitle(title: 'Riwayat'.tr),
                    if (list.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Belum ada token yang masuk atau terpakai.'.tr,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                        ),
                      ),
                    for (final (index, entry) in list.items.indexed)
                      _Entry(entry: entry, isLast: index == list.items.length - 1),
                  ],
                ),
              ),
              if (controller.isLoadingMore.value) const AppLoadingMore(),
            ],
          );
        }),
      ],
    );
  }
}

class _Allowance extends StatelessWidget {
  const _Allowance({required this.summary, required this.onTopUp});

  final AiTokenSummary summary;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary.dailyLimit > 0) ...[
          Text('Pesan gratis hari ini'.tr, textAlign: TextAlign.center, style: muted),
          const SizedBox(height: 12),
          Center(
            child: _Ring(remaining: summary.remainingToday, limit: summary.dailyLimit),
          ),
          const SizedBox(height: 10),
          Text(
            summary.remainingToday > 0 ? 'Terisi lagi besok'.tr : 'Habis untuk hari ini, terisi lagi besok'.tr,
            textAlign: TextAlign.center,
            style: muted,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(height: 1, color: AppColors.mutedSurface),
          ),
        ],
        Row(
          spacing: 12,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Iconsax.coin, size: 21, color: AppColors.onAccent),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cadangan token'.tr, style: muted),
                  Text('@count token'.trParams({'count': '${summary.balance}'}), style: text.titleLarge),
                  if (summary.messageCost > 0)
                    Text('Cukup untuk @count pesan'.trParams({'count': '${summary.paidMessages}'}), style: muted),
                ],
              ),
            ),
            AppButton(label: 'Isi ulang'.tr, variant: AppButtonVariant.link, onPressed: onTopUp),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Icon(Iconsax.info_circle, size: 16, color: AppColors.mutedForeground),
            Expanded(
              child: Text(
                summary.messageCost > 0
                    ? 'Pesan gratis harian dipakai dulu. Token baru terpakai setelah jatah hari ini habis.'.tr
                    : 'Saat ini pesan ke Libbi tidak bisa dibayar dengan token.'.tr,
                style: muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.remaining, required this.limit});

  final int remaining;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Semantics(
      label: '@remaining dari @limit pesan gratis tersisa'.trParams({'remaining': '$remaining', 'limit': '$limit'}),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 132,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: limit == 0 ? 0 : (remaining / limit).clamp(0, 1),
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              color: AppColors.primary,
              backgroundColor: AppColors.accent,
            ),
            // Large text shrinks inside the ring instead of spilling out of it.
            Padding(
              padding: const EdgeInsets.all(20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$remaining', style: text.headlineMedium?.copyWith(height: 1.1)),
                    Text(
                      'dari @limit gratis'.trParams({'limit': '$limit'}),
                      style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.entry, required this.isLast});

  final AiTokenEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isIn = entry.amount > 0;
    final (icon, label) = switch (entry.type) {
      AiTokenEntryType.usage => (Iconsax.message_text, 'Pesan ke Libbi'.tr),
      AiTokenEntryType.usageReturn => (Iconsax.rotate_left, 'Pesan gagal, token kembali'.tr),
      AiTokenEntryType.purchase => (Iconsax.add_circle, 'Isi ulang token'.tr),
      AiTokenEntryType.refundHold => (Iconsax.clock, 'Ditahan selama refund diproses'.tr),
      AiTokenEntryType.refundRelease => (Iconsax.rotate_left, 'Refund ditolak, token kembali'.tr),
    };
    final date = entry.createdAt;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.mutedSurface)),
        ),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isIn ? AppColors.accent : AppColors.background,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 19, color: isIn ? AppColors.onAccent : AppColors.mutedForeground),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.titleSmall),
                  if (date != null)
                    Text(
                      '${DateText.nearDay(date)}, ${DateText.time(date)}',
                      style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                    ),
                ],
              ),
            ),
            Text(
              isIn ? '+${entry.amount}' : '${entry.amount}',
              style: text.titleSmall?.copyWith(color: isIn ? AppColors.primary : null),
            ),
          ],
        ),
      ),
    );
  }
}
