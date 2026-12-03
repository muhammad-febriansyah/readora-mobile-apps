import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'widgets.dart';

/// Offers a newer version that is not required yet. True to update.
abstract final class AppUpdateSheet {
  static Future<bool?> show(String? version) => AppSheet.show<bool>(builder: (_) => _Content(version: version));
}

class _Content extends StatelessWidget {
  const _Content({required this.version});

  final String? version;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 14,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(16)),
              child: const Icon(Iconsax.magic_star, size: 24, color: AppColors.onAccent),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (version) {
                    final version? => 'Versi @version sudah ada'.trParams({'version': version}),
                    null => 'Versi baru sudah ada'.tr,
                  }, style: text.titleLarge),
                  Text(
                    'Kamu masih bisa pakai versi ini.'.tr,
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Perbarui untuk perbaikan dan fitur terbaru. Tidak lama, dan datamu tetap aman.'.tr,
          style: text.bodyMedium,
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Perbarui sekarang'.tr,
          icon: Iconsax.import_1,
          size: AppButtonSize.lg,
          isExpanded: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 6),
        AppButton(
          label: 'Nanti saja'.tr,
          variant: AppButtonVariant.ghost,
          isExpanded: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
