import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/membership_plan.dart';
import '../controllers/plans_controller.dart';
import 'widgets/plan_sheets.dart';

/// The book the reader wanted to go on with sits on top, with what is still
/// locked; without a book, a short promise. The plans follow as small cards in
/// a row, the best offer chosen first.
class PlansView extends GetView<PlansController> {
  const PlansView({super.key});

  /// A warm backdrop under a book, a green one otherwise.
  static const _bookTint = Color(0xFFE9DDCF);
  static const _plainTint = Color(0xFFDDEFE5);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plans = controller.plans.value;
      final error = controller.error.value;
      final plan = controller.plan;
      final opening = controller.opening;

      return AppGreenPage(
        statusBar: SystemUiOverlayStyle.dark,
        greenHeight: 560,
        backdrop: _Backdrop(color: opening == null ? _plainTint : _bookTint),
        onRefresh: controller.reload,
        header: AppPageBar(
          title: '',
          icon: Icons.close_rounded,
          color: AppColors.foreground,
          buttonColor: AppColors.card.withValues(alpha: 0.7),
        ),
        bottomBar: plan == null
            ? null
            : Obx(
                () => _Bar(
                  controller: controller,
                  plan: plan,
                  total: controller.total,
                  label: opening == null ? 'Pilih paket'.tr : 'Buka semua bab'.tr,
                ),
              ),
        children: [
          if (controller.isMember)
            AppPageCard(
              top: 16,
              child: AppEmptyState(
                icon: Iconsax.crown_1,
                title: 'Kamu sudah anggota'.tr,
                description: 'Paket baru bisa dibeli setelah membership berakhir.'.tr,
                action: AppButton(label: 'Lihat membership'.tr, onPressed: controller.openMembership),
              ),
            ),
          if (opening != null) _BookHeader(opening: opening) else const _PlainHeader(),
          if (plans == null)
            error == null
                ? const _Skeleton()
                : AppPageCard(
                    top: 16,
                    child: AppLoadError(message: error, onRetry: controller.load),
                  )
          else if (plan == null)
            AppPageCard(
              top: 16,
              child: AppEmptyState(icon: Iconsax.crown_1, title: 'Belum ada paket yang dijual'.tr),
            )
          else ...[
            _PlanRow(controller: controller, plans: plans),
            const _Benefits(),
            Obx(() => _CouponRow(controller: controller, coupon: controller.coupon)),
            const _Note(),
          ],
        ],
      );
    });
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // The overscroll above the page keeps the first color.
          stops: const [0.4, 0.7, 1],
          colors: [color, Color.lerp(color, AppColors.background, 0.5)!, AppColors.background],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Without a book: what membership opens.
class _PlainHeader extends StatelessWidget {
  const _PlainHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
      child: Column(
        children: [
          const AppLibbi(size: 64),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              'Buka semua ringkasan'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 24,
                height: 1.25,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.foreground,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Semua ringkasan, audio, dan Libbi dalam satu paket.'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// The book the reader was in, with how much of it is still locked.
class _BookHeader extends StatelessWidget {
  const _BookHeader({required this.opening});

  final PlansOpening opening;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final book = opening.book;
    final total = opening.chaptersCount;
    final locked = opening.lockedChapters.clamp(0, total);
    final open = total - locked;
    final audio = opening.audioMinutes;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Color(0x80000000), offset: Offset(0, 22), blurRadius: 34, spreadRadius: -16),
                  ],
                ),
                child: AppCover(title: book.title, url: book.coverUrl, width: 118, radius: 12),
              ),
              Positioned(
                right: -12,
                bottom: -12,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0x55000000), blurRadius: 16, offset: Offset(0, 8), spreadRadius: -8),
                    ],
                  ),
                  child: const Icon(Iconsax.unlock, size: 21, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Semantics(
            header: true,
            child: Text(
              'Lanjutkan @title'.trParams({'title': book.title}),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 22,
                height: 1.25,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.foreground,
              ),
            ),
          ),
          if (total > 0 && locked > 0) ...[
            const SizedBox(height: 4),
            Text(
              '@open dari @count bab sudah terbuka'.trParams({'open': '$open', 'count': '$total'}),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
            ),
            const SizedBox(height: 14),
            _ChapterBar(open: open, total: total),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '@count bab terbuka'.trParams({'count': '$open'}),
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                ),
                const Icon(Iconsax.lock_1, size: 13, color: AppColors.mutedForeground),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    audio == null
                        ? '@count bab terkunci'.trParams({'count': '$locked'})
                        : '@count bab + audio @minutes menit'.trParams({'count': '$locked', 'minutes': '$audio'}),
                    textAlign: TextAlign.end,
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One segment per chapter: green for the open ones.
class _ChapterBar extends StatelessWidget {
  const _ChapterBar({required this.open, required this.total});

  final int open;
  final int total;

  /// More chapters than this are drawn as one bar split by share.
  static const _maxSegments = 16;

  @override
  Widget build(BuildContext context) {
    final segments = total.clamp(1, _maxSegments);
    final openSegments = (open * segments / total).ceil();

    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (var index = 0; index < segments; index++)
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: index < openSegments ? AppColors.primary : AppColors.foreground.withValues(alpha: 0.12),
                  borderRadius: AppRadius.fullAll,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The plans as small cards in a row. The chosen one is wider and outlined.
class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.controller, required this.plans});

  final PlansController controller;
  final List<MembershipPlan> plans;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Text('Pilih paket'.tr, style: text.titleMedium),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (final (index, plan) in plans.indexed)
                  _PlanCard(plan: plan, isChosen: index == controller.index.value, onTap: () => controller.show(index)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.isChosen, required this.onTap});

  final MembershipPlan plan;
  final bool isChosen;
  final VoidCallback onTap;

  /// What sets the plan apart: the people it covers, the price per day of a
  /// discounted plan, or how long it lasts.
  String get _detail {
    final days = plan.durationDays;

    if (plan.seats > 1) {
      return days == null
          ? '@count akun, selamanya'.trParams({'count': '${plan.seats}'})
          : '@count akun, @days hari'.trParams({'count': '${plan.seats}', 'days': '$days'});
    }

    if (days == null) {
      return 'Selamanya'.tr;
    }

    return plan.savingPercent > 0
        ? '@amount/hari'.trParams({'amount': Rupiah.format((plan.price / days).round())})
        : '@count hari'.trParams({'count': '$days'});
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compare = plan.compareAtPrice;
    final isAnimated = !MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: isChosen,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: isAnimated ? const Duration(milliseconds: 200) : Duration.zero,
              width: isChosen ? 156 : 138,
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              decoration: BoxDecoration(
                color: isChosen ? AppColors.card : AppColors.card.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isChosen ? AppColors.primary : Colors.transparent, width: 2),
                boxShadow: isChosen
                    ? const [
                        BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -20),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Rupiah.format(plan.price),
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                  if (compare != null)
                    Text(
                      Rupiah.format(compare),
                      style: text.bodySmall?.copyWith(
                        color: AppColors.mutedForeground,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  const Spacer(),
                  const SizedBox(height: 6),
                  Text(_detail, style: text.bodySmall?.copyWith(color: AppColors.primary)),
                ],
              ),
            ),
            if (plan.savingPercent > 0)
              Positioned(
                top: -10,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: isChosen ? AppColors.primary : AppColors.mutedForeground,
                    borderRadius: AppRadius.fullAll,
                  ),
                  child: Text(
                    'Hemat @percent%'.trParams({'percent': '${plan.savingPercent}'}),
                    textScaler: TextScaler.noScaling,
                    style: GoogleFonts.poppins(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits();

  static const _items = [
    (Iconsax.book_1, 'Baca semua ringkasan sampai selesai'),
    (Iconsax.headphone, 'Dengarkan audionya, juga saat layar mati'),
    (Iconsax.magic_star, 'Diskusi dengan Libbi tentang isi buku'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppPageCard(
      top: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Yang kamu dapat'.tr, style: text.titleMedium),
          for (final (icon, label) in _items)
            Row(
              spacing: 12,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(11)),
                  child: Icon(icon, size: 18, color: AppColors.onAccent),
                ),
                Expanded(child: Text(label.tr, style: text.bodyMedium)),
              ],
            ),
        ],
      ),
    );
  }
}

class _CouponRow extends StatelessWidget {
  const _CouponRow({required this.controller, required this.coupon});

  final PlansController controller;
  final CouponPrice? coupon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final coupon = this.coupon;

    return AppPageCard(
      top: 12,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: coupon == null ? () => PlanSheets.askCoupon(controller) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Row(
              spacing: 12,
              children: [
                const Icon(Iconsax.ticket, size: 21, color: AppColors.primary),
                Expanded(
                  child: coupon == null
                      ? Text('Punya kode kupon?'.tr, style: text.bodyMedium)
                      : Text(
                          '@code, hemat @amount'.trParams({
                            'code': coupon.code,
                            'amount': Rupiah.format(coupon.discount),
                          }),
                          style: text.titleSmall,
                        ),
                ),
                if (coupon == null)
                  const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
                  )
                else
                  IconButton(
                    onPressed: controller.removeCoupon,
                    tooltip: 'Lepas kupon'.tr,
                    icon: const Icon(Iconsax.close_circle, size: 20, color: AppColors.mutedForeground),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Icon(Iconsax.shield_tick, size: 18, color: AppColors.mutedForeground),
          Expanded(
            child: Text('Bayar sekali, tidak diperpanjang otomatis. Bisa ajukan refund dalam 7 hari.'.tr, style: style),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.controller, required this.plan, required this.total, required this.label});

  final PlansController controller;
  final MembershipPlan plan;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppBottomBar(
      child: Row(
        spacing: 14,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  plan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Rupiah.format(total),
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
              label: label,
              size: AppButtonSize.lg,
              isExpanded: true,
              onPressed: controller.isMember ? null : controller.checkout,
            ),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat paket'.tr,
      child: const Padding(
        padding: EdgeInsets.fromLTRB(20, 40, 20, 0),
        child: Row(
          spacing: 10,
          children: [
            AppSkeleton(width: 156, height: 112, radius: 18),
            AppSkeleton(width: 138, height: 112, radius: 18),
            Expanded(child: AppSkeleton(width: double.infinity, height: 112, radius: 18)),
          ],
        ),
      ),
    );
  }
}
