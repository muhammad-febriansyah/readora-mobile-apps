import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../../../routes/app_links.dart';
import '../controllers/orders_controller.dart';
import 'widgets/refund_sheet.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  /// An order that still waits for payment goes to its payment page.
  Future<void> _open(OrderItem order) async {
    if (order.status == 'pending') {
      await Get.toNamed<void>(AppLinks.paymentStatus(order.id));
      await controller.reload();

      return;
    }

    await AppSheet.show<void>(
      title: order.name,
      builder: (_) => _Detail(order: order),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      greenHeight: 130,
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AppPageBar(title: 'Pesanan'.tr),
      ),
      children: [
        AppPagedCard<OrderItem>(
          controller: controller,
          empty: AppEmptyState(
            icon: Iconsax.receipt_2,
            title: 'Belum ada pesanan'.tr,
            description: 'Paket yang kamu beli akan muncul di sini.'.tr,
          ),
          itemBuilder: (order, isLast) => _OrderTile(order: order, onTap: () => _open(order)),
        ),
      ],
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.onTap});

  final OrderItem order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final createdAt = order.createdAt;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.name, style: text.titleSmall),
                  if (createdAt != null)
                    Text(
                      DateText.dayMonthYear(createdAt),
                      style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                    ),
                ],
              ),
            ),
            // At most 45% of the width, so a long status never pushes the row off the screen.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  Text(Rupiah.format(order.total), style: text.titleSmall),
                  AppBadge(
                    label: order.refundStatus == null
                        ? OrderLabels.status(order.status)
                        : OrderLabels.refund(order.refundStatus!),
                    variant: order.refundStatus == null ? OrderLabels.variant(order.status) : AppBadgeVariant.neutral,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.order});

  final OrderItem order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final paidAt = order.paidAt;

    return Column(
      spacing: 12,
      children: [
        for (final (label, value) in [
          ('Nomor pesanan'.tr, order.number),
          ('Status'.tr, OrderLabels.status(order.status)),
          if (order.refundStatus case final refund?) ('Refund'.tr, OrderLabels.refund(refund)),
          ('Harga'.tr, Rupiah.format(order.subtotal)),
          if (order.discount > 0) ('Potongan'.tr, '-${Rupiah.format(order.discount)}'),
          ('Total'.tr, Rupiah.format(order.total)),
          if (paidAt != null) ('Dibayar'.tr, '${DateText.dayMonthYear(paidAt)}, ${DateText.time(paidAt)}'),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text(label, style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground)),
              Expanded(
                child: Text(value, textAlign: TextAlign.end, style: text.titleSmall),
              ),
            ],
          ),
      ],
    );
  }
}
