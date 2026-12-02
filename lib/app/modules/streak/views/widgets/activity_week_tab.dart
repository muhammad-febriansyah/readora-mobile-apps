import 'dart:math';

import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/reading_activity.dart';
import '../../controllers/streak_controller.dart';
import '../streak_view.dart';
import 'activity_tile.dart';

class ActivityWeekTab extends StatelessWidget {
  const ActivityWeekTab({super.key, required this.controller});

  final StreakController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final week = controller.week.value;

      if (week == null) {
        return Semantics(
          label: 'Memuat aktivitas'.tr,
          child: const ActivityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                AppSkeleton(width: 130, height: 14),
                AppSkeleton(width: 110, height: 32),
                AppSkeleton(width: double.infinity, height: 180, radius: 12),
              ],
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ActivityCard(
            padding: const EdgeInsets.fromLTRB(18, 10, 8, 14),
            child: _Chart(controller: controller, week: week),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(
                  child: _Stat(
                    icon: Iconsax.flash,
                    color: const Color(0xFFB45309),
                    value: '${week.streakDays}',
                    label: 'hari streak'.tr,
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Iconsax.tick_circle,
                    color: AppColors.primary,
                    value: '${week.completedCount}',
                    label: 'selesai'.tr,
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Iconsax.clock,
                    color: const Color(0xFF1D4ED8),
                    value: '${DateText.minutes(week.averageSeconds)}',
                    label: 'menit per hari'.tr,
                  ),
                ),
              ],
            ),
          ),
          if (week.recent.isNotEmpty)
            ActivityCard(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 2),
                    child: Text('Terakhir dibaca'.tr, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  for (final item in week.recent) ActivityTile(item: item, onTap: () => controller.open(item)),
                ],
              ),
            ),
        ],
      );
    });
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.controller, required this.week});

  final StreakController controller;
  final ActivityWeek week;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final minutes = DateText.minutes(week.totalSeconds);
    final difference = minutes - DateText.minutes(week.previousSeconds);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateText.range(week.start, week.end),
                style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
              ),
            ),
            IconButton(
              onPressed: () => controller.moveWeek(-1),
              tooltip: 'Minggu sebelumnya'.tr,
              icon: const Icon(Iconsax.arrow_left_2, size: 18),
            ),
            IconButton(
              onPressed: controller.canGoToNextWeek ? () => controller.moveWeek(1) : null,
              tooltip: 'Minggu berikutnya'.tr,
              icon: const Icon(Iconsax.arrow_right_3, size: 18),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text.rich(
                TextSpan(
                  text: '$minutes ',
                  style: GoogleFonts.poppins(
                    fontSize: 34,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -1,
                    color: AppColors.foreground,
                  ),
                  children: [
                    TextSpan(
                      text: 'menit'.tr,
                      style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w500, letterSpacing: 0),
                    ),
                  ],
                ),
              ),
              if (difference != 0)
                AppBadge(
                  label: (difference > 0 ? '@count menit lebih lama' : '@count menit lebih singkat').trParams({
                    'count': '${difference.abs()}',
                  }),
                  icon: difference > 0 ? Iconsax.arrow_up_3 : Iconsax.arrow_down,
                  variant: difference > 0 ? AppBadgeVariant.accent : AppBadgeVariant.secondary,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          // Its own Obx: this widget is built outside the tab's Obx, which would not see a tap.
          child: Obx(
            () => ActivityBars(
              start: week.start,
              seconds: week.seconds,
              selected: controller.selectedBar.value,
              onSelect: (index) => controller.selectedBar.value = index,
            ),
          ),
        ),
        if (week.totalSeconds == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 10),
            child: Text(
              'Belum ada bacaan di minggu ini.'.tr,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
            ),
          ),
      ],
    );
  }
}

/// Minutes of each day. A tap on a day shows its number.
class ActivityBars extends StatelessWidget {
  const ActivityBars({
    super.key,
    required this.start,
    required this.seconds,
    required this.selected,
    required this.onSelect,
  });

  static const _axisWidth = 30.0;
  static const _labelHeight = 26.0;

  /// Room for the number above the highest bar.
  static const _headroom = 34.0;
  static const _height = 190.0;

  final DateTime start;
  final List<int> seconds;
  final int? selected;
  final ValueChanged<int> onSelect;

  /// The first round number that fits every bar.
  static int topOf(int highest) {
    const steps = [10, 20, 30, 60, 90, 120, 180, 240, 360, 480, 720, 1440];

    return steps.firstWhere((step) => step >= highest, orElse: () => highest);
  }

  @override
  Widget build(BuildContext context) {
    final minutes = [for (final value in seconds) DateText.minutes(value)];
    final top = topOf(minutes.fold(0, max));

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: SizedBox(
        height: _height + _labelHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _GridPainter(top: top, scaler: MediaQuery.textScalerOf(context)),
                ),
              ),
            ),
            Positioned.fill(
              left: _axisWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, value) in minutes.indexed)
                    Expanded(
                      child: _Bar(
                        date: DateTime(start.year, start.month, start.day + index),
                        minutes: value,
                        fraction: top == 0 ? 0 : value / top,
                        isSelected: index == selected,
                        onTap: () => onSelect(index),
                      ),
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

class _Bar extends StatelessWidget {
  const _Bar({
    required this.date,
    required this.minutes,
    required this.fraction,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final int minutes;
  final double fraction;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const room = ActivityBars._height - ActivityBars._headroom;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${DateText.longDay(date)}, ${'@minutes menit'.trParams({'minutes': '$minutes'})}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              height: ActivityBars._height,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: 22,
                    height: max(minutes > 0 ? 4.0 : 0.0, fraction * room),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.chartSoft,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      bottom: fraction * room + 7,
                      // The number may be wider than the column of its day.
                      child: UnconstrainedBox(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.foreground, borderRadius: AppRadius.fullAll),
                          child: Text(
                            '$minutes',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: AppColors.card,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: ActivityBars._labelHeight,
              child: Center(
                child: Text(
                  DateText.weekday(date),
                  maxLines: 1,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? AppColors.foreground : AppColors.mutedForeground,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hairlines at zero, the middle, and the top.
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.top, required this.scaler});

  final int top;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.mutedSurface
      ..strokeWidth = 1;

    for (final value in [0, top ~/ 2, top]) {
      final y = ActivityBars._height - (top == 0 ? 0 : value / top) * (ActivityBars._height - ActivityBars._headroom);
      canvas.drawLine(Offset(ActivityBars._axisWidth, y), Offset(size.width, y), line);

      final label = TextPainter(
        text: TextSpan(
          text: '$value',
          style: GoogleFonts.poppins(fontSize: 10, color: AppColors.mutedForeground),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      label
        ..paint(canvas, Offset(ActivityBars._axisWidth - 8 - label.width, y - label.height / 2))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.top != top || oldDelegate.scaler != scaler;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 21,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground,
              ),
            ),
            Text(label, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
          ],
        ),
      ),
    );
  }
}
