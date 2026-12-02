import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../../../routes/app_links.dart';
import '../controllers/orders_controller.dart';
import 'widgets/order_detail.dart';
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

    await AppSheet.show<void>(builder: (_) => OrderDetail(order: order));
  }

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      statusBar: SystemUiOverlayStyle.dark,
      backdrop: const ColoredBox(color: AppColors.background),
      onRefresh: controller.reload,
      onEnd: controller.loadMore,
      header: AppPageBar(title: 'Pesanan'.tr, color: AppColors.foreground, buttonColor: AppColors.card),
      children: [
        Obx(() {
          final list = controller.list.value;
          final error = controller.error.value;

          if (list == null) {
            return error == null
                ? const _Loading()
                : AppPageCard(
                    top: 16,
                    minHeight: 280,
                    child: AppLoadError(message: error, onRetry: controller.load),
                  );
          }

          if (list.items.isEmpty) {
            return AppPageCard(
              top: 16,
              minHeight: 280,
              child: AppEmptyState(
                icon: Iconsax.receipt_2,
                title: 'Belum ada pesanan'.tr,
                description: 'Paket yang kamu beli akan muncul di sini.'.tr,
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              for (final order in list.items) _OrderCard(order: order, onTap: () => _open(order)),
              if (controller.isLoadingMore.value) const AppLoadingMore(),
            ],
          );
        }),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final OrderItem order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final createdAt = order.createdAt;
    final refund = order.refundStatus;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Material(
        color: AppColors.card,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(order.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                    ),
                    // At most 45% of the width, so a long status never pushes the name off the row.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
                      child: AppBadge(
                        label: refund == null ? OrderLabels.status(order.status) : OrderLabels.refund(refund),
                        variant: refund == null ? OrderLabels.variant(order.status) : OrderLabels.refundVariant(refund),
                      ),
                    ),
                  ],
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        [if (createdAt != null) DateText.dayMonthYear(createdAt), order.number].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                      ),
                    ),
                    Text(Rupiah.format(order.total), style: text.titleSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cards shaped like the orders, while the first page loads.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat'.tr,
      child: Column(
        children: [
          const SizedBox(height: 6),
          for (var card = 0; card < 4; card++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.card, borderRadius: AppRadius.lgAll),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    spacing: 12,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [AppSkeleton(width: 120), AppSkeleton(width: 64, height: 20, radius: 10)],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [AppSkeleton(width: 150, height: 12), AppSkeleton(width: 80, height: 14)],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
