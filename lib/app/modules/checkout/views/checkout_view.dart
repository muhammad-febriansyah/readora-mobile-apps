import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/membership_plan.dart';
import '../controllers/checkout_controller.dart';
import 'widgets/code_sheet.dart';

/// The chosen plan, the codes, and what is paid.
class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plan = controller.plan.value;
      final error = controller.error.value;

      return AppGreenPage(
        greenHeight: 240,
        header: AppPageBar(title: 'Pembayaran'.tr),
        bottomBar: plan == null ? null : _PayBar(controller: controller),
        children: [
          if (plan == null)
            AppPageCard(
              top: 16,
              minHeight: 280,
              child: error == null ? const AppLoadingMore() : AppLoadError(message: error, onRetry: controller.load),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: AppMemberCard(
                heading: 'Paket dipilih'.tr,
                title: plan.name,
                subtitle: _describe(plan),
                hasOutline: true,
                trailing: plan.savingPercent > 0
                    ? AppBadge(
                        label: 'Hemat @percent%'.trParams({'percent': '${plan.savingPercent}'}),
                        variant: AppBadgeVariant.success,
                      )
                    : null,
              ),
            ),
            AppPageCard(
              top: 12,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
              child: Column(
                children: [
                  _CodeRow(
                    icon: Iconsax.ticket_discount,
                    label: 'Kupon'.tr,
                    applied: controller.coupon.value == null
                        ? null
                        : '@code dipakai'.trParams({'code': controller.coupon.value!.code}),
                    onAdd: () => CodeSheet.show(
                      title: 'Kode kupon'.tr,
                      button: 'Pakai kupon'.tr,
                      onSubmit: controller.applyCoupon,
                    ),
                    onRemove: controller.removeCoupon,
                  ),
                  const Divider(height: 1, color: AppColors.mutedSurface),
                  _CodeRow(
                    icon: Iconsax.people,
                    label: 'Kode afiliasi'.tr,
                    applied: controller.referral.value,
                    onAdd: () => CodeSheet.show(
                      title: 'Kode afiliasi'.tr,
                      button: 'Pakai kode'.tr,
                      maxLength: 20,
                      onSubmit: controller.applyReferral,
                    ),
                    onRemove: controller.removeReferral,
                  ),
                ],
              ),
            ),
            AppPageCard(
              top: 12,
              child: _Details(controller: controller, plan: plan),
            ),
          ],
        ],
      );
    });
  }

  static String _describe(MembershipPlan plan) {
    final parts = [
      if (plan.durationDays case final days?) '@days hari'.trParams({'days': '$days'}) else 'Selamanya'.tr,
      '@count akun'.trParams({'count': '${plan.seats}'}),
      if (plan.months >= 2) '@price/bulan'.trParams({'price': Rupiah.format((plan.price / plan.months).round())}),
    ];

    return parts.join(' · ');
  }
}

class _CodeRow extends StatelessWidget {
  const _CodeRow({
    required this.icon,
    required this.label,
    required this.applied,
    required this.onAdd,
    required this.onRemove,
  });

  final IconData icon;
  final String label;

  /// What is used now, or null.
  final String? applied;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final value = applied;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, size: 21, color: AppColors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleSmall),
                if (value != null) Text(value, style: text.bodySmall?.copyWith(color: AppColors.primary)),
              ],
            ),
          ),
          AppButton(
            label: value == null ? 'Tambah'.tr : 'Hapus'.tr,
            variant: AppButtonVariant.link,
            size: AppButtonSize.sm,
            onPressed: value == null ? onAdd : onRemove,
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.controller, required this.plan});

  final CheckoutController controller;
  final MembershipPlan plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.mutedForeground);
    final coupon = controller.coupon.value;

    Widget line(String label, String value, {TextStyle? labelStyle, TextStyle? valueStyle}) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        spacing: 12,
        children: [
          Expanded(child: Text(label, style: labelStyle ?? muted)),
          Text(value, style: valueStyle ?? text.titleSmall),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Rincian'.tr, style: text.titleMedium),
        line(plan.name, Rupiah.format(plan.price)),
        if (coupon != null)
          line(
            'Kupon @code'.trParams({'code': coupon.code}),
            '-${Rupiah.format(coupon.discount)}',
            valueStyle: text.titleSmall?.copyWith(color: AppColors.primary),
          ),
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Divider(height: 1, color: AppColors.mutedSurface),
        ),
        line('Total'.tr, Rupiah.format(controller.total), labelStyle: text.titleMedium, valueStyle: text.titleMedium),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Icon(Iconsax.shield_tick, size: 16, color: AppColors.primary),
            Expanded(
              child: Text(
                'Kamu akan memilih cara bayar di halaman SingaPay. Refund bisa diajukan dalam 7 hari setelah bayar.'.tr,
                style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PayBar extends StatelessWidget {
  const _PayBar({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppBottomBar(
      child: Obx(
        () => Row(
          spacing: 14,
          children: [
            // Like the plans page: a large total shrinks instead of squeezing the button.
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total'.tr, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Rupiah.format(controller.total),
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: AppButton(
                label: 'Bayar'.tr,
                icon: Iconsax.lock_1,
                size: AppButtonSize.lg,
                isExpanded: true,
                isLoading: controller.isPaying.value,
                onPressed: controller.pay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
