import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/cover_tint.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/membership_plan.dart';
import '../controllers/plans_controller.dart';
import 'widgets/plan_sheets.dart';

/// Each plan is a membership card. The page takes on the color of the one in
/// front.
class PlansView extends GetView<PlansController> {
  const PlansView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final plans = controller.plans.value;
      final error = controller.error.value;
      final plan = controller.plan;

      return AppGreenPage(
        statusBar: SystemUiOverlayStyle.dark,
        greenHeight: 560,
        backdrop: _Backdrop(controller: controller, count: plans?.length ?? 0),
        onRefresh: controller.reload,
        header: AppPageBar(
          title: 'Paket membership'.tr,
          icon: Icons.close_rounded,
          color: AppColors.foreground,
          buttonColor: AppColors.card.withValues(alpha: 0.7),
        ),
        bottomBar: plan == null ? null : Obx(() => _Bar(controller: controller, plan: plan, total: controller.total)),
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
          if (controller.opening case final opening?) _Book(opening: opening) else const _Title(),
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
            _Cards(controller: controller, plans: plans),
            _Facts(plan: plan),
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
  const _Backdrop({required this.controller, required this.count});

  final PlansController controller;
  final int count;

  static Widget _gradient(Color color) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        // The overscroll above the page keeps the first color.
        stops: const [0.42, 0.75, 1],
        colors: [color, Color.lerp(color, AppColors.background, 0.55)!, AppColors.background],
      ),
    ),
    child: const SizedBox.expand(),
  );

  @override
  Widget build(BuildContext context) {
    final pages = controller.pages;
    final colors = [for (var index = 0; index < count; index++) CoverTint.soft(MemberColors.at(index).$1)];

    if (pages == null || colors.isEmpty) {
      return _gradient(CoverTint.soft(MemberColors.own.$1));
    }

    return AnimatedBuilder(
      animation: pages,
      builder: (context, _) {
        final page = pages.hasClients && pages.position.haveDimensions
            ? pages.page ?? controller.index.value.toDouble()
            : controller.index.value.toDouble();

        return _gradient(CoverTint.between(colors, page));
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: Text(
              'Pilih kartu anggotamu'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 25,
                height: 1.25,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.foreground,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Geser untuk melihat paket lain'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// The book the reader was in, with what is still locked.
class _Book extends StatelessWidget {
  const _Book({required this.opening});

  final PlansOpening opening;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final book = opening.book;
    final locked = opening.lockedChapters;
    final audio = opening.audioMinutes;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(color: Color(0x73000000), offset: Offset(0, 18), blurRadius: 26, spreadRadius: -12),
                  ],
                ),
                child: AppCover(title: book.title, url: book.coverUrl, width: 96),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleLarge),
                    if (book.authors.isNotEmpty)
                      Text(
                        book.authorLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                      ),
                    const SizedBox(height: 12),
                    _Step(icon: Iconsax.tick_circle, label: 'Bab 1, bisa dibaca'.tr, isDone: true),
                    if (locked > 0)
                      _Step(
                        icon: Iconsax.lock_1,
                        label: 'Bab @from sampai @to, terkunci'.trParams({
                          'from': '${opening.chaptersCount - locked + 1}',
                          'to': '${opening.chaptersCount}',
                        }),
                      ),
                    if (audio != null)
                      _Step(
                        icon: Iconsax.lock_1,
                        label: 'Audio @minutes menit, terkunci'.trParams({'minutes': '$audio'}),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            locked > 0
                ? 'Masih ada @count bab lagi untukmu'.trParams({'count': '$locked'})
                : 'Baca sampai bab terakhir'.tr,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, this.isDone = false});

  final IconData icon;
  final String label;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: isDone ? AppColors.primary : AppColors.card.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: isDone ? AppColors.onPrimary : AppColors.foreground),
          ),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.controller, required this.plans});

  static const _height = 196.0;

  final PlansController controller;
  final List<MembershipPlan> plans;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Column(
        children: [
          SizedBox(
            height: _height * scale + 34,
            child: PageView.builder(
              controller: controller.pages,
              clipBehavior: Clip.none,
              itemCount: plans.length,
              onPageChanged: controller.show,
              itemBuilder: (context, index) => Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: _card(plans[index], index, _height * scale),
                ),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                for (var index = 0; index < plans.length; index++)
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    width: index == controller.index.value ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: index == controller.index.value
                          ? MemberColors.at(index).$1
                          : AppColors.foreground.withValues(alpha: 0.16),
                      borderRadius: AppRadius.fullAll,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(MembershipPlan plan, int index, double height) {
    final days = plan.durationDays;

    return AppMemberCard(
      heading: 'Readora',
      title: plan.name,
      subtitle: [
        if (days == null) 'Selamanya'.tr else '@count hari'.trParams({'count': '$days'}),
        '@count orang'.trParams({'count': '${plan.seats}'}),
      ].join(', '),
      amount: Rupiah.format(plan.price),
      colors: MemberColors.at(index),
      minHeight: height,
      trailing: plan.savingPercent > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.onPrimary.withValues(alpha: 0.18),
                borderRadius: AppRadius.fullAll,
              ),
              child: Text(
                'Hemat @percent%'.trParams({'percent': '${plan.savingPercent}'}),
                style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
              ),
            )
          : null,
    );
  }
}

/// Up to three numbers about the plan in front.
class _Facts extends StatelessWidget {
  const _Facts({required this.plan});

  final MembershipPlan plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final days = plan.durationDays;

    final facts = [
      if (plan.months > 1) (Rupiah.format((plan.price / plan.months).round()), 'per bulan'.tr),
      if (plan.seats > 1) (Rupiah.format((plan.price / plan.seats).round()), 'per orang'.tr),
      if (plan.saving > 0) (Rupiah.format(plan.saving), 'lebih hemat'.tr),
      if (days == null) ('∞', 'selamanya'.tr) else ('$days', 'hari'.tr),
      if (plan.seats == 1) ('1', 'orang'.tr),
    ].take(3).toList();

    return AppPageCard(
      top: 16,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        children: [
          for (final (index, (value, label)) in facts.indexed)
            Expanded(
              child: MergeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: index == 0
                      ? null
                      : const BoxDecoration(
                          border: Border(left: BorderSide(color: AppColors.mutedSurface)),
                        ),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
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
  const _Bar({required this.controller, required this.plan, required this.total});

  final PlansController controller;
  final MembershipPlan plan;
  final int total;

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
              label: 'Pilih paket'.tr,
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
        padding: EdgeInsets.symmetric(horizontal: 42),
        child: AppSkeleton(width: double.infinity, height: 196, radius: 22),
      ),
    );
  }
}
