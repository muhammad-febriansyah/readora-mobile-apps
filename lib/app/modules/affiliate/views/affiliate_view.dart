import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/affiliate.dart';
import '../controllers/affiliate_controller.dart';
import 'widgets/affiliate_history.dart';
import 'widgets/withdraw_sheet.dart';

/// The code, where the commission is, and what happened to it.
class AffiliateView extends GetView<AffiliateController> {
  const AffiliateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final account = controller.account.value;
      final error = controller.error.value;
      final isActive = account?.state == AffiliateState.active;

      return AppGreenPage(
        greenHeight: account == null ? 300 : 230,
        onRefresh: controller.reload,
        header: AppPageBar(title: 'Afiliasi'.tr),
        bottomBar: switch (account) {
          null when controller.isLoaded.value => _JoinBar(controller: controller),
          final account? when isActive => AppBottomBar(
            child: AppButton(
              label: account.canWithdraw
                  ? 'Tarik @amount'.trParams({'amount': Rupiah.format(account.available)})
                  : 'Tarik saldo'.tr,
              icon: Iconsax.bank,
              size: AppButtonSize.lg,
              isExpanded: true,
              onPressed: account.canWithdraw ? () => WithdrawSheet.show(controller, account) : null,
            ),
          ),
          _ => null,
        },
        children: [
          if (!controller.isLoaded.value)
            AppPageCard(
              top: 16,
              minHeight: 260,
              child: error == null ? const AppLoadingMore() : AppLoadError(message: error, onRetry: controller.load),
            )
          else if (account == null)
            const _Join()
          else ...[
            _CodeCard(account: account, controller: controller),
            if (account.state != AffiliateState.active)
              AppPageCard(
                top: 12,
                padding: const EdgeInsets.all(14),
                child: AppAlert(
                  title: account.state == AffiliateState.pending
                      ? 'Menunggu persetujuan admin'.tr
                      : 'Akun afiliasi ditangguhkan'.tr,
                  description: account.state == AffiliateState.pending
                      ? 'Kodemu baru bisa dipakai setelah disetujui.'.tr
                      : 'Kode ini tidak bisa dipakai untuk sementara. Hubungi kami lewat Bantuan.'.tr,
                  isDestructive: account.state == AffiliateState.suspended,
                ),
              ),
            _Journey(account: account),
            AppPageCard(
              top: 12,
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
              child: AffiliateHistory(entries: account.history),
            ),
          ],
        ],
      );
    });
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.account, required this.controller});

  final AffiliateAccount account;
  final AffiliateController controller;

  @override
  Widget build(BuildContext context) {
    final isActive = account.state == AffiliateState.active;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: AppMemberCard(
        heading: 'Kode afiliasimu'.tr,
        title: account.code,
        subtitle: 'Komisi @percent% dari setiap paket yang dibayar'.trParams({
          'percent': '${account.commissionPercent}',
        }),
        hasOutline: true,
        trailing: isActive
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  AppRoundButton(
                    tooltip: 'Salin kode'.tr,
                    onTap: controller.copyCode,
                    child: const Icon(Iconsax.copy, size: 20, color: AppColors.onPrimary),
                  ),
                  AppRoundButton(
                    tooltip: 'Bagikan kode'.tr,
                    background: AppColors.card,
                    onTap: controller.shareCode,
                    child: const Icon(Iconsax.export_1, size: 20, color: AppColors.primary),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

/// From the code to the bank account, with the money at each step.
class _Journey extends StatelessWidget {
  const _Journey({required this.account});

  final AffiliateAccount account;

  @override
  Widget build(BuildContext context) {
    final release = account.nextReleaseAt;

    return AppPageCard(
      top: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Dari kode sampai rekening'.tr, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 14),
          _Step(
            icon: Iconsax.export_1,
            title: 'Kode dipakai'.tr,
            detail: '@count pembelian dengan kodemu'.trParams({'count': '${account.salesCount}'}),
            value: '${account.salesCount}',
            tone: _Tone.done,
          ),
          _Step(
            icon: Iconsax.clock,
            title: 'Menunggu 7 hari'.tr,
            detail: release == null
                ? 'Selama pembeli masih bisa refund'.tr
                : 'Cair mulai @date'.trParams({'date': DateText.dayMonth(release)}),
            value: Rupiah.format(account.pending),
            tone: account.pending > 0 ? _Tone.waiting : _Tone.idle,
          ),
          _Step(
            icon: Iconsax.wallet_2,
            title: 'Bisa ditarik'.tr,
            detail: 'Minimal @amount'.trParams({'amount': Rupiah.format(account.minimumWithdrawal)}),
            value: Rupiah.format(account.available),
            tone: account.available > 0 ? _Tone.done : _Tone.idle,
          ),
          _Step(
            icon: Iconsax.bank,
            title: 'Masuk rekening'.tr,
            detail: 'Ditransfer admin'.tr,
            value: Rupiah.format(account.withdrawn),
            tone: account.withdrawn > 0 ? _Tone.done : _Tone.idle,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

enum _Tone { done, waiting, idle }

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.title,
    required this.detail,
    required this.value,
    required this.tone,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String value;
  final _Tone tone;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (background, foreground) = switch (tone) {
      _Tone.done => (AppColors.primary, AppColors.onPrimary),
      _Tone.waiting => (AppColors.warning, AppColors.onWarning),
      _Tone.idle => (AppColors.mutedSurface, AppColors.mutedForeground),
    };

    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                  child: Icon(icon, size: 20, color: foreground),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: tone == _Tone.done ? AppColors.chartSoft : AppColors.mutedSurface,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 1, bottom: isLast ? 0 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleSmall),
                    Text(detail, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
            ),
            // At most 40% of the width, right next to the edge; a big amount shrinks to fit.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topRight,
                  child: Text(value, style: text.titleSmall),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Join extends StatelessWidget {
  const _Join();

  static const _rules = [
    (Iconsax.user_tick, 'Daftar, lalu tunggu persetujuan admin'),
    (Iconsax.ticket, 'Dapat kode untuk dibagikan'),
    (Iconsax.percentage_circle, 'Komisi dari setiap paket yang dibayar dengan kodemu'),
    (Iconsax.bank, 'Tarik mulai Rp50.000, setelah masa refund 7 hari'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
          child: Column(
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Iconsax.gift, size: 32, color: AppColors.onPrimary),
              ),
              const SizedBox(height: 14),
              Text(
                'Ajak teman membaca, dapat komisi'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
        ),
        AppPageCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            children: [
              for (final (index, (icon, rule)) in _rules.indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    border: index == _rules.length - 1
                        ? null
                        : const Border(bottom: BorderSide(color: AppColors.mutedSurface)),
                  ),
                  child: Row(
                    spacing: 14,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppRadius.mdAll),
                        child: Icon(icon, size: 20, color: AppColors.onAccent),
                      ),
                      Expanded(child: Text(rule.tr, style: text.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JoinBar extends StatelessWidget {
  const _JoinBar({required this.controller});

  final AffiliateController controller;

  @override
  Widget build(BuildContext context) {
    return AppBottomBar(
      child: Obx(() {
        if (!controller.isEmailVerified) {
          return AppButton(
            label: 'Verifikasi email untuk mendaftar'.tr,
            icon: Iconsax.sms,
            size: AppButtonSize.lg,
            isExpanded: true,
            onPressed: controller.openVerifyEmail,
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            AppCheckbox(
              value: controller.acceptsRules.value,
              label: 'Aku akan memberi tahu bahwa aku mendapat komisi saat membagikan kode, dan tidak memakai spam.'.tr,
              onChanged: (value) => controller.acceptsRules.value = value,
            ),
            AppButton(
              label: 'Daftar afiliasi'.tr,
              size: AppButtonSize.lg,
              isExpanded: true,
              isLoading: controller.isApplying.value,
              onPressed: controller.acceptsRules.value ? controller.apply : null,
            ),
          ],
        );
      }),
    );
  }
}
