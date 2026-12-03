import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'widgets.dart';

/// Explains why Readora wants the approximate location, before the phone asks.
/// True to go on to the system question.
abstract final class AppLocationSheet {
  static Future<bool?> show() => AppSheet.show<bool>(builder: (_) => const _Content());
}

class _Content extends StatelessWidget {
  const _Content();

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
              child: const Icon(Iconsax.location, size: 24, color: AppColors.onAccent),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bantu kami mengenal pembaca'.tr, style: text.titleLarge),
                  Text(
                    'Hanya lokasi perkiraan, bukan lokasi persis.'.tr,
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Kami ingin tahu dari daerah mana pembaca Readora berasal. Yang disimpan hanya kabupaten/kota, provinsi, dan negara. Titik lokasimu tidak dikirim dan tidak disimpan.'
              .tr,
          style: text.bodyMedium,
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Izinkan'.tr,
          icon: Iconsax.location_tick,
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
