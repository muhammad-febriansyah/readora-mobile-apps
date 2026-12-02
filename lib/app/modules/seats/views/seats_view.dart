import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../../../routes/app_pages.dart';
import '../../orders/views/widgets/refund_sheet.dart';
import '../../profile/views/profile_view.dart';
import '../controllers/seats_controller.dart';

/// The membership: its card, the people who share it, and the last order.
class SeatsView extends GetView<SeatsController> {
  const SeatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final overview = controller.overview.value;
      final error = controller.error.value;
      final membership = overview?.membership;

      return AppGreenPage(
        greenHeight: 230,
        onRefresh: controller.reload,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: AppPageBar(title: 'Membership'.tr),
        ),
        children: [
          if (overview == null)
            AppPageCard(
              minHeight: 260,
              child: error == null ? const AppLoadingMore() : AppLoadError(message: error, onRetry: controller.load),
            )
          else if (membership == null)
            AppPageCard(
              child: AppEmptyState(
                icon: Iconsax.crown_1,
                title: 'Belum ada membership'.tr,
                description: 'Pilih paket untuk membaca semua bab.'.tr,
                action: AppButton(label: 'Lihat paket'.tr, onPressed: () => Get.offNamed<void>(Routes.PLANS)),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppMemberCard(
                heading: 'Kartu anggota'.tr,
                title: membership.plan,
                subtitle: ProfileView.membershipPeriod(membership),
                hasOutline: true,
                minHeight: 160,
                trailing: membership.seats > 1
                    ? AppBadge(label: '@count orang'.trParams({'count': '${membership.seats}'}))
                    : null,
              ),
            ),
            if (controller.seats.value case final seats?) _Seats(controller: controller, seats: seats),
            if (overview.lastOrder case final order?) _Order(order: order, onRefunded: controller.reload),
          ],
        ],
      );
    });
  }
}

class _Seats extends StatelessWidget {
  const _Seats({required this.controller, required this.seats});

  final SeatsController controller;
  final SeatPlan seats;

  @override
  Widget build(BuildContext context) {
    final owner = controller.auth.user.value;

    return AppPageCard(
      top: 12,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionTitle(
            title: 'Anggota keluarga'.tr,
            note: '@count dari @total'.trParams({'count': '${1 + seats.members.length}', 'total': '${seats.seats}'}),
          ),
          _Seat(
            leading: AppAvatar(name: owner?.name ?? '', imageUrl: controller.auth.avatarUrl, size: 42),
            title: owner?.name ?? '',
            subtitle: 'Pemilik'.tr,
          ),
          for (final (:id, :name) in seats.members)
            _Seat(
              leading: AppAvatar(name: name, size: 42),
              title: name,
              subtitle: 'Bergabung'.tr,
              trailing: IconButton(
                onPressed: () => controller.remove(id, name),
                tooltip: 'Keluarkan @name'.trParams({'name': name}),
                icon: const Icon(Iconsax.user_remove, size: 20, color: AppColors.mutedForeground),
              ),
            ),
          for (final (:id, :code) in seats.invites)
            _Seat(
              leading: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(color: AppColors.mutedSurface, shape: BoxShape.circle),
                child: const Icon(Iconsax.sms, size: 20, color: AppColors.mutedForeground),
              ),
              title: code,
              subtitle: 'Menunggu diterima'.tr,
              trailing: Row(
                children: [
                  IconButton(
                    onPressed: () => controller.share(code),
                    tooltip: 'Bagikan kode'.tr,
                    icon: const Icon(Iconsax.export_1, size: 20, color: AppColors.primary),
                  ),
                  IconButton(
                    onPressed: () => controller.cancelInvite(id),
                    tooltip: 'Batalkan undangan'.tr,
                    icon: const Icon(Iconsax.close_circle, size: 20, color: AppColors.destructive),
                  ),
                ],
              ),
            ),
          if (seats.hasRoom) ...[
            const SizedBox(height: 14),
            Obx(
              () => AppButton(
                label: 'Undang orang'.tr,
                icon: Iconsax.user_add,
                isLoading: controller.isInviting.value,
                onPressed: controller.invite,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({required this.leading, required this.title, required this.subtitle, this.trailing});

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        spacing: 12,
        children: [
          leading,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                Text(subtitle, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _Order extends StatelessWidget {
  const _Order({required this.order, required this.onRefunded});

  final LastOrder order;
  final Future<bool> Function() onRefunded;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final until = order.refundableUntil;
    final paidAt = order.paidAt;
    final refund = order.refundStatus;

    return AppPageCard(
      top: 12,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionTitle(title: 'Pesanan terakhir'.tr),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.plan, style: text.titleSmall),
                    if (paidAt != null) Text(DateText.dayMonthYear(paidAt), style: muted),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Rupiah.format(order.total), style: text.titleSmall),
                    Text(
                      refund == null ? 'Lunas'.tr : OrderLabels.refund(refund),
                      textAlign: TextAlign.end,
                      style: text.labelMedium?.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (until != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: AppColors.mutedSurface),
            ),
            Row(
              spacing: 8,
              children: [
                const Icon(Iconsax.shield_tick, size: 18, color: AppColors.mutedForeground),
                Expanded(
                  child: Text(
                    'Refund bisa diajukan sampai @date.'.trParams({'date': DateText.dayMonth(until)}),
                    style: muted,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    if (await RefundSheet.show(order.id)) {
                      await onRefunded();
                    }
                  },
                  child: Text('Ajukan'.tr),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
