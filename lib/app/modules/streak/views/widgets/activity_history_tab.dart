import 'package:get/get.dart' show Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../controllers/streak_controller.dart';
import '../streak_view.dart';
import 'activity_tile.dart';

/// What was read, grouped by day.
class ActivityHistoryTab extends StatelessWidget {
  const ActivityHistoryTab({super.key, required this.controller});

  final StreakController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final history = controller.history.value;

      if (history == null) {
        return Semantics(
          label: 'Memuat aktivitas'.tr,
          child: const ActivityCard(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                ActivityTileSkeleton(),
                ActivityTileSkeleton(),
                ActivityTileSkeleton(),
                ActivityTileSkeleton(),
              ],
            ),
          ),
        );
      }

      if (history.items.isEmpty) {
        return ActivityCard(
          child: AppEmptyState(
            icon: Iconsax.clock,
            title: 'Belum ada riwayat'.tr,
            description: 'Mulai membaca, catatannya akan muncul di sini.'.tr,
          ),
        );
      }

      final text = Theme.of(context).textTheme;
      final children = <Widget>[];
      DateTime? shown;

      for (final item in history.items) {
        if (item.date != shown) {
          shown = item.date;
          children.add(
            Padding(
              padding: EdgeInsets.fromLTRB(18, children.isEmpty ? 6 : 16, 18, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(header: true, child: Text(DateText.nearDay(item.date), style: text.titleSmall)),
                  ),
                  Text(
                    DateText.length(history.totals[item.date] ?? 0),
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          );
        }

        children.add(ActivityTile(item: item, onTap: () => controller.open(item)));
      }

      return ActivityCard(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [...children, if (controller.isLoadingMore.value) const ActivityTileSkeleton()],
        ),
      );
    });
  }
}
