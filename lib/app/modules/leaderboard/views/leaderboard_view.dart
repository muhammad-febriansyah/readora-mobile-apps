import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/leaderboard_controller.dart';
import 'widgets/leaderboard_parts.dart';

class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

  /// How far the green runs under the first card when there is no podium.
  static const _cardOverlap = 40.0;

  Future<void> _openMenu() async {
    final isShown = await AppSheet.show<bool>(
      title: 'Papan peringkat'.tr,
      builder: (context) => Column(
        children: [
          AppMenuTile(icon: Iconsax.eye, label: 'Tampilkan namaku'.tr, onTap: () => Navigator.of(context).pop(true)),
          AppMenuTile(
            icon: Iconsax.eye_slash,
            label: 'Sembunyikan namaku'.tr,
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );

    if (isShown != null) {
      await controller.setListed(isShown: isShown);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final rows = controller.rows.value;
      final error = controller.error.value;
      final hasPodium = rows != null && rows.isNotEmpty;
      final me = rows?.firstWhereOrNull((row) => row.isMe);

      return AppGreenPage(
        greenHeight: 0,
        backdrop: const SizedBox.shrink(),
        onRefresh: controller.reload,
        bottomBar: me == null ? null : LeaderboardMyPlace(row: me),
        // The green grows with the podium, so the header paints it itself.
        header: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -(MediaQuery.paddingOf(context).top + 400),
              left: 0,
              right: 0,
              bottom: hasPodium ? 0 : -_cardOverlap,
              child: const AppGreenBackdrop(),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPageBar(
                  title: 'Papan peringkat'.tr,
                  action: AppRoundButton(
                    tooltip: 'Pilihan lain'.tr,
                    onTap: _openMenu,
                    child: const Icon(Iconsax.more, size: 20, color: AppColors.onPrimary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: LeaderboardPeriods(
                    isThisWeek: controller.isThisWeek.value,
                    onChanged: (thisWeek) => controller.show(thisWeek: thisWeek),
                  ),
                ),
                if (hasPodium)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                    child: LeaderboardPodium(rows: rows.take(3).toList()),
                  )
                else
                  const SizedBox(height: 18),
              ],
            ),
          ],
        ),
        children: [
          if (!hasPodium)
            AppPageCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              minHeight: 280,
              child: switch ((rows, error)) {
                (final _?, _) => AppEmptyState(
                  icon: Iconsax.cup,
                  title: 'Papan masih kosong'.tr,
                  description: 'Hanya pembaca yang mau tampil yang muncul di sini.'.tr,
                ),
                (_, final error?) => AppLoadError(message: error, onRetry: controller.load),
                _ => const AppLoadingMore(),
              },
            )
          else if (rows.length > 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Material(
                color: AppColors.card,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (final (index, row) in rows.skip(3).indexed)
                        LeaderboardRowTile(row: row, isFirst: index == 0),
                    ],
                  ),
                ),
              ),
            ),
          if (rows != null && !controller.isListed)
            AppPageCard(
              top: 12,
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text('Namamu belum tampil di papan ini.'.tr, style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  AppButton(
                    label: 'Ikut tampil'.tr,
                    size: AppButtonSize.sm,
                    isLoading: controller.isSaving.value,
                    onPressed: () => controller.setListed(isShown: true),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}
