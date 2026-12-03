import 'dart:math' as math;

import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/reading_activity.dart';
import '../../controllers/streak_controller.dart';
import '../streak_view.dart';

/// The gold of the busiest hours on the clock.
const _gold = Color(0xFFF2C14E);

/// The colors of the topics, most read first. The rest of the topics are grey.
const _topicColors = [AppColors.primary, Color(0xFF1D4ED8), Color(0xFFB45309), Color(0xFF9D174D), Color(0xFF6D28D9)];
const _otherColor = Color(0xFF9A9DA3);

/// The reading style of the last 30 days, on the green above [ActivityHabitsTab]:
/// when of the day the reader reads, as a clock of 24 bars.
class ActivityHabitsHero extends StatelessWidget {
  const ActivityHabitsHero({super.key, required this.habits});

  final ActivityHabits habits;

  /// Null when there is nothing to say yet, so the tab shows its empty state.
  static String? titleOf(ActivityHabits habits) {
    final topic = habits.topTopic?.name;

    if (habits.totalMinutes <= 0) {
      return null;
    }

    if (topic == null) {
      return switch (habits.partOfDay) {
        'morning' => 'Pembaca pagi'.tr,
        'afternoon' => 'Pembaca siang'.tr,
        'evening' => 'Pembaca sore'.tr,
        'night' => 'Pembaca malam'.tr,
        _ => null,
      };
    }

    final title = switch (habits.partOfDay) {
      'morning' => 'Pembaca pagi yang suka @topic',
      'afternoon' => 'Pembaca siang yang suka @topic',
      'evening' => 'Pembaca sore yang suka @topic',
      'night' => 'Pembaca malam yang suka @topic',
      _ => 'Kamu paling sering membaca @topic',
    };

    return title.trParams({'topic': topic});
  }

  @override
  Widget build(BuildContext context) {
    final title = titleOf(habits) ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Gaya bacamu · @days hari'.trParams({'days': '${habits.days}'}).toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppColors.onPrimary.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 24,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: AppColors.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (habits.hasHours) Center(child: _HourClock(habits: habits)) else const _HoursNote(),
        ],
      ),
    );
  }
}

/// The topics of the last 30 days, below the reading style.
class ActivityHabitsTab extends StatelessWidget {
  const ActivityHabitsTab({super.key, required this.controller});

  final StreakController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final habits = controller.habits.value;

      if (habits == null) {
        return Semantics(
          label: 'Memuat aktivitas'.tr,
          child: const ActivityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                AppSkeleton(width: 120, height: 12),
                AppSkeleton(width: 220, height: 24),
                Center(child: AppSkeleton(width: 190, height: 190, radius: 95)),
                AppSkeleton(width: double.infinity, height: 10, radius: 5),
              ],
            ),
          ),
        );
      }

      if (ActivityHabitsHero.titleOf(habits) == null) {
        return ActivityCard(
          child: AppEmptyState(
            icon: Iconsax.clock,
            title: 'Belum ada kebiasaan baca'.tr,
            description: 'Baca beberapa hari, topik dan jam bacamu akan muncul di sini.'.tr,
          ),
        );
      }

      if (habits.topics.isEmpty) {
        return const SizedBox.shrink();
      }

      return _Topics(topics: habits.topics);
    });
  }
}

/// Shown on the green instead of the clock while no hours were recorded.
class _HoursNote extends StatelessWidget {
  const _HoursNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.onPrimary.withValues(alpha: 0.12), borderRadius: AppRadius.lgAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          const Icon(Iconsax.clock, size: 20, color: _gold),
          Expanded(
            child: Text(
              'Jam baca mulai dicatat hari ini. Baca sebentar, polanya akan muncul di sini.'.tr,
              style: GoogleFonts.poppins(fontSize: 13, height: 1.5, color: AppColors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// 24 bars around a circle, longer for more minutes, the busiest hours in gold.
class _HourClock extends StatelessWidget {
  const _HourClock({required this.habits});

  static const _size = 230.0;

  final ActivityHabits habits;

  static String _hour(int hour) => '$hour'.padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final start = habits.peakStart;
    final end = habits.peakEnd;
    final label = GoogleFonts.poppins(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.onPrimary.withValues(alpha: 0.65),
    );

    return Semantics(
      image: true,
      excludeSemantics: true,
      label: start == null || end == null
          ? 'Jam baca'.tr
          : 'Paling sering membaca pukul @start–@end'.trParams({
              'start': '${_hour(start)}.00',
              'end': '${_hour(end)}.00',
            }),
      // The clock is a drawing, so larger text does not grow it.
      child: MediaQuery.withNoTextScaling(
        child: SizedBox.square(
          dimension: _size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: CustomPaint(painter: _HourClockPainter(habits))),
              Container(
                width: 70,
                height: 70,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: AppColors.onPrimary.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        switch (habits.partOfDay) {
                          'morning' => Iconsax.sun_fog,
                          'afternoon' => Iconsax.sun_1,
                          'evening' => Iconsax.cloud_sunny,
                          'night' => Iconsax.moon,
                          _ => Iconsax.clock,
                        },
                        size: 22,
                        color: _gold,
                      ),
                      if (start != null && end != null)
                        Text(
                          '${_hour(start)}–${_hour(end)}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onPrimary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(top: 0, child: Text('00', style: label)),
              Positioned(right: 0, child: Text('06', style: label)),
              Positioned(bottom: 0, child: Text('12', style: label)),
              Positioned(left: 0, child: Text('18', style: label)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HourClockPainter extends CustomPainter {
  const _HourClockPainter(this.habits);

  static const _inner = 46.0;
  static const _shortest = 12.0;
  static const _longest = 46.0;
  static const _thickness = 6.0;

  final ActivityHabits habits;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final most = habits.hours.fold(0, (best, minutes) => math.max(best, minutes));
    final paint = Paint()
      ..strokeWidth = _thickness
      ..strokeCap = StrokeCap.round;

    for (final (hour, minutes) in habits.hours.indexed) {
      // Midnight at the top, going clockwise.
      final angle = hour / 24 * 2 * math.pi - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final length = _shortest + (most == 0 ? 0 : minutes / most) * (_longest - _shortest);

      paint.color = habits.isPeak(hour) && minutes > 0 ? _gold : AppColors.onPrimary.withValues(alpha: 0.25);
      canvas.drawLine(center + direction * _inner, center + direction * (_inner + length), paint);
    }
  }

  @override
  bool shouldRepaint(_HourClockPainter oldDelegate) => oldDelegate.habits != habits;
}

/// Colored chips with the share of each topic, and one bar of all shares.
class _Topics extends StatelessWidget {
  const _Topics({required this.topics});

  final List<HabitTopic> topics;

  @override
  Widget build(BuildContext context) {
    var colorIndex = 0;
    final colored = [
      for (final topic in topics)
        (topic, topic.isOther ? _otherColor : _topicColors[colorIndex++ % _topicColors.length]),
    ];

    return ActivityCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Topik yang kamu baca'.tr, style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (topic, color) in colored)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: AppRadius.fullAll),
                  child: Text(
                    '${topic.name} · ${topic.share}%',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: topic.isOther ? AppColors.mutedForeground : color,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: AppRadius.fullAll,
              child: SizedBox(
                height: 10,
                child: Row(
                  spacing: 3,
                  children: [
                    for (final (topic, color) in colored)
                      if (topic.share > 0)
                        Expanded(
                          flex: topic.share,
                          child: ColoredBox(color: color),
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
