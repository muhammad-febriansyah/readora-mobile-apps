import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/reading_activity.dart';
import '../../controllers/streak_controller.dart';
import '../streak_view.dart';
import 'activity_tile.dart';

/// A calendar where longer days are darker. A tap on a day lists its books.
class ActivityMonthTab extends StatelessWidget {
  const ActivityMonthTab({super.key, required this.controller});

  final StreakController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final month = controller.month.value;

      if (month == null) {
        return Semantics(
          label: 'Memuat aktivitas'.tr,
          child: const ActivityCard(child: AppSkeleton(width: double.infinity, height: 330, radius: 14)),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ActivityCard(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
            child: _Calendar(controller: controller, month: month),
          ),
          ActivityCard(
            child: Row(
              spacing: 16,
              children: [
                Expanded(
                  child: _Total(label: 'Total'.tr, value: DateText.length(month.totalSeconds)),
                ),
                Expanded(
                  child: _Total(
                    label: 'Hari aktif'.tr,
                    value: '@count dari @total'.trParams({
                      'count': '${month.activeDays}',
                      'total': '${month.daysInMonth}',
                    }),
                  ),
                ),
              ],
            ),
          ),
          _Day(controller: controller),
        ],
      );
    });
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.controller, required this.month});

  final StreakController controller;
  final ActivityMonth month;

  static const _gap = 5.0;

  /// Minutes at which a day gets the next shade.
  static const _steps = [1, 6, 13, 20];

  static int levelOf(int seconds) {
    final minutes = DateText.minutes(seconds);

    return _steps.where((step) => minutes >= step).length;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final offset = DateTime(month.month.year, month.month.month).weekday - 1;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => controller.moveMonth(-1),
                tooltip: 'Bulan sebelumnya'.tr,
                icon: const Icon(Iconsax.arrow_left_2, size: 18),
              ),
              Expanded(
                child: Text(DateText.monthYear(month.month), textAlign: TextAlign.center, style: text.titleMedium),
              ),
              IconButton(
                onPressed: controller.canGoForward ? () => controller.moveMonth(1) : null,
                tooltip: 'Bulan berikutnya'.tr,
                icon: const Icon(Iconsax.arrow_right_3, size: 18),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              spacing: _gap,
              children: [
                for (final day in DateText.weekdays)
                  Expanded(
                    child: Text(
                      day.tr,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.mutedForeground),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var row = 0; row * 7 < offset + month.daysInMonth; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: _gap),
              // Its own Obx, so the outline follows the day that was tapped.
              child: Obx(
                () => Row(
                  spacing: _gap,
                  children: [
                    for (var column = 0; column < 7; column++) Expanded(child: _cell(row * 7 + column - offset + 1)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 4,
              children: [
                Text('0', style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                for (final color in AppColors.heat)
                  Container(
                    width: 17,
                    height: 11,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                  ),
                Text('20+ menit'.tr, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(int day) {
    if (day < 1 || day > month.daysInMonth) {
      return const SizedBox(height: 42);
    }

    final seconds = month.seconds[day] ?? 0;
    final level = levelOf(seconds);
    final date = DateTime(month.month.year, month.month.month, day);
    final isFuture = date.isAfter(DateTime.now());
    final isSelected = controller.selectedDay.value == day;

    return Semantics(
      button: !isFuture,
      selected: isSelected,
      label: '${DateText.longDay(date)}, ${DateText.length(seconds)}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isFuture ? null : () => controller.selectDay(day),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: isSelected ? Border.all(color: AppColors.foreground, width: 2) : null,
          ),
          decoration: BoxDecoration(
            color: isFuture ? AppColors.card : AppColors.heat[level],
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            '$day',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isFuture
                  ? AppColors.mutedForeground.withValues(alpha: 0.5)
                  : level >= 3
                  ? AppColors.onPrimary
                  : AppColors.foreground,
            ),
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.poppins(fontSize: 21, fontWeight: FontWeight.w600, color: AppColors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.controller});

  final StreakController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selectedDay.value;

      if (selected == null) {
        return const SizedBox.shrink();
      }

      final text = Theme.of(context).textTheme;
      final month = controller.month.value?.month ?? controller.shownMonth.value;
      final seconds = controller.month.value?.seconds[selected] ?? 0;
      final day = controller.day.value;
      final books = {...?day?.items.map((item) => item.book.slug)}.length;

      return ActivityCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateText.longDay(DateTime(month.year, month.month, selected)),
                    style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                  ),
                  Text(
                    [
                      seconds == 0 ? 'Tidak membaca'.tr : DateText.length(seconds),
                      if (books > 0) '@count buku'.trParams({'count': '$books'}),
                    ].join(', '),
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
            if (seconds > 0 && day == null) const ActivityTileSkeleton(),
            for (final item in day?.items ?? const <ActivityItem>[])
              ActivityTile(item: item, onTap: () => controller.open(item)),
          ],
        ),
      );
    });
  }
}
