import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../../../routes/app_pages.dart';
import '../../orders/views/widgets/refund_sheet.dart';
import '../../profile/views/profile_view.dart';
import '../controllers/seats_controller.dart';

/// The gold of the owner's crown.
const _gold = Color(0xFFF2C14E);

/// The membership: who sits in each seat of it, the invitation code, and the last order.
class SeatsView extends GetView<SeatsController> {
  const SeatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final overview = controller.overview.value;
      final error = controller.error.value;
      final membership = overview?.membership;
      final seats = controller.seats.value;

      return AppGreenPage(
        statusBar: SystemUiOverlayStyle.dark,
        greenHeight: 360,
        backdrop: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // The overscroll above the page keeps the first color.
              stops: [0.5, 1],
              colors: [AppColors.accent, AppColors.background],
            ),
          ),
        ),
        onRefresh: controller.reload,
        header: AppPageBar(title: 'Membership'.tr, color: AppColors.foreground, buttonColor: AppColors.card),
        children: [
          if (overview == null)
            AppPageCard(
              top: 16,
              minHeight: 260,
              child: error == null ? const AppLoadingMore() : AppLoadError(message: error, onRetry: controller.load),
            )
          else if (membership == null)
            AppPageCard(
              top: 16,
              child: AppEmptyState(
                icon: Iconsax.crown_1,
                title: 'Belum ada membership'.tr,
                description: 'Pilih paket untuk membaca semua bab.'.tr,
                action: AppButton(label: 'Lihat paket'.tr, onPressed: () => Get.offNamed<void>(Routes.PLANS)),
              ),
            )
          else ...[
            if (seats != null)
              _Seats(controller: controller, seats: seats, membership: membership)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
            if (overview.lastOrder case final order?) _Order(order: order, onRefunded: controller.reload),
          ],
        ],
      );
    });
  }
}

/// Every seat of the plan in a row, the empty ones too, and the code that fills them.
class _Seats extends StatelessWidget {
  const _Seats({required this.controller, required this.seats, required this.membership});

  final SeatsController controller;
  final SeatPlan seats;
  final MembershipInfo membership;

  static const _columns = 4;
  static const _gap = 8.0;

  Future<void> _openInvite(String code, int id) async {
    final action = await AppSheet.show<VoidCallback>(
      title: code,
      builder: (context) {
        AppMenuTile tile(IconData icon, String label, VoidCallback action, {bool isDestructive = false}) => AppMenuTile(
          icon: icon,
          label: label,
          isDestructive: isDestructive,
          onTap: () => Navigator.of(context).pop(action),
        );

        return Column(
          children: [
            tile(Iconsax.copy, 'Salin kode'.tr, () => controller.copy(code)),
            tile(Iconsax.export_1, 'Bagikan kode'.tr, () => controller.share(code)),
            tile(Iconsax.close_circle, 'Batalkan undangan'.tr, () => controller.cancelInvite(id), isDestructive: true),
          ],
        );
      },
    );

    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final owner = controller.auth.user.value;
    final empty = (seats.seats - seats.taken).clamp(0, seats.seats);
    final latestInvite = seats.invites.lastOrNull;
    final config = Get.find<AppConfig>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              '@count dari @total kursi terisi'.trParams({'count': '${seats.taken}', 'total': '${seats.seats}'}),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.foreground),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${membership.plan} · ${ProfileView.membershipPeriod(membership)}',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;

              return Wrap(
                spacing: _gap,
                runSpacing: 16,
                children: [
                  _Slot(
                    width: width,
                    avatar: AppAvatar(name: owner?.name ?? '', imageUrl: controller.auth.avatarUrl, size: 62),
                    hasCrown: true,
                    name: owner?.name ?? '',
                    status: 'Pemilik'.tr,
                    statusColor: AppColors.primary,
                  ),
                  for (final (:id, :name, :avatarUrl) in seats.members)
                    _Slot(
                      width: width,
                      avatar: AppAvatar(name: name, imageUrl: config.mediaUrl(avatarUrl), size: 62),
                      name: name,
                      status: 'Bergabung'.tr,
                      statusColor: AppColors.onInfo,
                      actionLabel: 'Keluarkan @name'.trParams({'name': name}),
                      onTap: () => controller.remove(id, name),
                    ),
                  for (final (:id, :code) in seats.invites)
                    _Slot(
                      width: width,
                      avatar: const _Circle(
                        color: AppColors.warning,
                        icon: Iconsax.sms,
                        iconColor: AppColors.onWarning,
                      ),
                      name: code,
                      status: 'Menunggu diterima'.tr,
                      statusColor: AppColors.onWarning,
                      actionLabel: code,
                      onTap: () => _openInvite(code, id),
                    ),
                  for (var seat = 0; seat < empty; seat++)
                    Obx(
                      () => _Slot(
                        width: width,
                        avatar: _DashedCircle(isLoading: controller.isInviting.value),
                        name: 'Undang'.tr,
                        nameColor: AppColors.primary,
                        actionLabel: 'Undang orang'.tr,
                        onTap: controller.invite,
                      ),
                    ),
                ],
              );
            },
          ),
          if (latestInvite != null || seats.hasRoom) ...[
            const SizedBox(height: 26),
            CustomPaint(
              foregroundPainter: _DashedBorderPainter(
                color: AppColors.primary.withValues(alpha: 0.35),
                radius: AppRadius.hero,
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: AppRadius.heroAll),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Kode undangan'.tr,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                    ),
                    if (latestInvite != null) ...[
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SelectableText(
                          latestInvite.code,
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Salin'.tr,
                              icon: Iconsax.copy,
                              variant: AppButtonVariant.secondary,
                              isExpanded: true,
                              onPressed: () => controller.copy(latestInvite.code),
                            ),
                          ),
                          Expanded(
                            child: AppButton(
                              label: 'Bagikan'.tr,
                              icon: Iconsax.export_1,
                              isExpanded: true,
                              onPressed: () => controller.share(latestInvite.code),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Obx(
                        () => AppButton(
                          label: 'Undang orang'.tr,
                          icon: Iconsax.user_add,
                          isExpanded: true,
                          isLoading: controller.isInviting.value,
                          onPressed: controller.invite,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Anggota yang menerima undangan langsung bisa membaca semua ringkasan.'.tr,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// One seat: who sits in it and how far they are, or a button to invite someone.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.width,
    required this.avatar,
    required this.name,
    this.status,
    this.statusColor = AppColors.mutedForeground,
    this.nameColor = AppColors.foreground,
    this.hasCrown = false,
    this.actionLabel,
    this.onTap,
  });

  final double width;
  final Widget avatar;
  final String name;
  final String? status;
  final Color statusColor;
  final Color nameColor;
  final bool hasCrown;

  /// What a tap does, for screen readers.
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final firstName = name.trim().split(' ').first;

    return Semantics(
      button: onTap != null,
      label: [name, ?status, ?actionLabel].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    avatar,
                    if (hasCrown)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: _gold,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.card, width: 2),
                          ),
                          child: const Icon(Iconsax.crown_1, size: 12, color: AppColors.foreground),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  firstName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text.labelMedium?.copyWith(color: nameColor, fontWeight: FontWeight.w500),
                ),
                if (status != null)
                  Text(
                    status!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: text.labelSmall?.copyWith(color: statusColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.color, required this.icon, required this.iconColor});

  final Color color;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, size: 24, color: iconColor),
    );
  }
}

/// An empty seat.
class _DashedCircle extends StatelessWidget {
  const _DashedCircle({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: AppColors.mutedForeground.withValues(alpha: 0.45), radius: 31),
      child: SizedBox.square(
        dimension: 62,
        child: Center(
          child: isLoading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                )
              : const Icon(Iconsax.add, size: 26, color: AppColors.mutedForeground),
        ),
      ),
    );
  }
}

/// A dashed outline along a rounded rectangle, or a circle when the radius is half the side.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  static const _dash = 6.0;
  static const _space = 4.0;
  static const _width = 2.0;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius((Offset.zero & size).deflate(_width / 2), Radius.circular(radius - _width / 2)),
      );

    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _space) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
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
