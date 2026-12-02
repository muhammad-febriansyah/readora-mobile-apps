import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../controllers/leaderboard_controller.dart';

class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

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

      return AppGreenPage(
        greenHeight: 190,
        onRefresh: controller.reload,
        header: Column(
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
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: AppHeaderPill(
                      label: 'Minggu ini'.tr,
                      isSelected: controller.isThisWeek.value,
                      onTap: () => controller.show(thisWeek: true),
                    ),
                  ),
                  Expanded(
                    child: AppHeaderPill(
                      label: 'Sepanjang waktu'.tr,
                      isSelected: !controller.isThisWeek.value,
                      onTap: () => controller.show(thisWeek: false),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        children: [
          AppPageCard(
            padding: const EdgeInsets.symmetric(vertical: 8),
            minHeight: 280,
            child: switch ((rows, error)) {
              (final rows?, _) when rows.isEmpty => AppEmptyState(
                icon: Iconsax.cup,
                title: 'Papan masih kosong'.tr,
                description: 'Hanya pembaca yang mau tampil yang muncul di sini.'.tr,
              ),
              (final rows?, _) => Column(children: [for (final row in rows) _Row(row: row)]),
              (_, final error?) => AppLoadError(message: error, onRetry: controller.load),
              _ => const AppLoadingMore(),
            },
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

class _Row extends StatelessWidget {
  const _Row({required this.row});

  static const _medals = [Color(0xFFF2C94C), Color(0xFFC8CDD6), Color(0xFFE0A878)];

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final medal = row.rank <= _medals.length ? _medals[row.rank - 1] : AppColors.mutedSurface;

    return MergeSemantics(
      child: Container(
        color: row.isMe ? AppColors.accent : null,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: medal, shape: BoxShape.circle),
              child: Text(
                '${row.rank}',
                textScaler: TextScaler.noScaling,
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: Text(
                row.isMe ? '${row.name} (${'kamu'.tr})' : row.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
            ),
            Text(
              '@count selesai'.trParams({'count': '${row.count}'}),
              style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
