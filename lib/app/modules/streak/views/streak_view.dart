import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/streak_controller.dart';
import 'widgets/activity_habits_tab.dart';
import 'widgets/activity_history_tab.dart';
import 'widgets/activity_month_tab.dart';
import 'widgets/activity_share.dart';
import 'widgets/activity_week_tab.dart';

/// Reading activity in four views: what, this week, this month, and the reading habits.
class StreakView extends GetView<StreakController> {
  const StreakView({super.key});

  static const _overscroll = 400.0;

  /// How far the green reaches under the first card below the reading style.
  static const _greenUnderCard = 48.0;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical && notification.metrics.extentAfter < 400) {
              controller.loadMore();
            }

            return false;
          },
          child: AppRefresh(
            onRefresh: controller.reload,
            builder: (context, physics) => SingleChildScrollView(
              physics: physics,
              padding: EdgeInsets.only(bottom: padding.bottom + 24),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -_overscroll,
                    left: 0,
                    right: 0,
                    height: _overscroll + padding.top + 190,
                    child: const AppGreenBackdrop(),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, padding.top + 6, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Obx(() => _top(padding.top)), Obx(() => _content(context))],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The bar and the tabs. The habits add the reading style, with the green grown under it.
  Widget _top(double statusBar) {
    final habits = controller.habits.value;
    final hasStyle =
        controller.tab.value == ActivityTab.habits &&
        controller.error.value == null &&
        habits != null &&
        ActivityHabitsHero.titleOf(habits) != null;
    final top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Bar(controller: controller),
        const SizedBox(height: 14),
        _Tabs(controller: controller),
        const SizedBox(height: 18),
        if (hasStyle) ...[ActivityHabitsHero(habits: habits), const SizedBox(height: 34)],
      ],
    );

    if (!hasStyle) {
      return top;
    }

    // Starts where the usual green starts, so its books line up with it and cover it.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -(_overscroll + statusBar + 6),
          left: -16,
          right: -16,
          bottom: -_greenUnderCard,
          child: const AppGreenBackdrop(),
        ),
        top,
      ],
    );
  }

  Widget _content(BuildContext context) {
    final error = controller.error.value;

    if (error != null) {
      return ActivityCard(
        child: AppEmptyState(
          icon: Iconsax.wifi,
          title: 'Aktivitas belum bisa dimuat'.tr,
          description: error,
          action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: controller.load),
        ),
      );
    }

    return switch (controller.tab.value) {
      ActivityTab.history => ActivityHistoryTab(controller: controller),
      ActivityTab.week => ActivityWeekTab(controller: controller),
      ActivityTab.month => ActivityMonthTab(controller: controller),
      ActivityTab.habits => ActivityHabitsTab(controller: controller),
    };
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.controller});

  final StreakController controller;

  Future<void> _openMenu() async {
    final action = await AppSheet.show<VoidCallback>(
      title: 'Aktivitas baca'.tr,
      builder: (context) => Column(
        children: [
          AppMenuTile(
            icon: Iconsax.trash,
            label: 'Hapus riwayat'.tr,
            isDestructive: true,
            onTap: () => Navigator.of(context).pop(controller.deleteAll),
          ),
        ],
      ),
    );

    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppRoundButton(
          tooltip: 'Kembali'.tr,
          onTap: Get.back<void>,
          child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.onPrimary),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'Aktivitas baca'.tr,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
            ),
          ),
        ),
        Obx(
          () => controller.tab.value == ActivityTab.month && (controller.month.value?.totalSeconds ?? 0) > 0
              ? AppRoundButton(
                  tooltip: 'Bagikan'.tr,
                  onTap: () => ActivityShare.open(controller.month.value!),
                  child: const Icon(Iconsax.export_1, size: 20, color: AppColors.onPrimary),
                )
              : AppRoundButton(
                  tooltip: 'Pilihan lain'.tr,
                  onTap: _openMenu,
                  child: const Icon(Iconsax.more, size: 20, color: AppColors.onPrimary),
                ),
        ),
      ],
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.controller});

  final StreakController controller;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Obx(
        () => Row(
          spacing: 6,
          children: [
            for (final (tab, label) in const [
              (ActivityTab.history, 'Riwayat'),
              (ActivityTab.week, 'Minggu'),
              (ActivityTab.month, 'Bulan'),
              (ActivityTab.habits, 'Kebiasaan'),
            ])
              Expanded(
                child: AppHeaderPill(
                  label: label.tr,
                  isSelected: controller.tab.value == tab,
                  isCompact: true,
                  onTap: () => controller.show(tab),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The white card of this page.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: AppRadius.heroAll,
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
