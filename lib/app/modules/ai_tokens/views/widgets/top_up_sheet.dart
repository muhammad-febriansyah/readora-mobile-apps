import 'package:get/get.dart' show Get, GetNavigation, Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_toast.dart';
import '../../../../core/utils/rupiah.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/ai_tokens.dart';
import '../../../../routes/app_pages.dart';
import '../../controllers/ai_tokens_controller.dart';

/// The packages. The chosen one is paid on the SingaPay page.
abstract final class TopUpSheet {
  static Future<void> show(AiTokensController controller) async {
    final package = await AppSheet.show<AiTopUpPackage>(
      title: 'Isi ulang token'.tr,
      builder: (_) => _Content(controller: controller),
    );

    if (package == null) {
      return;
    }

    if (await controller.buy(package) case final message?) {
      AppToast.error('Pembayaran belum bisa dimulai'.tr, message: message);
    }
  }
}

class _Content extends StatefulWidget {
  const _Content({required this.controller});

  final AiTokensController controller;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  AiTopUpPackage? _chosen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final controller = widget.controller;

    if (!controller.isMember) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          AppAlert(
            title: 'Isi ulang hanya untuk anggota'.tr,
            description: 'Berlangganan dulu, lalu tambah token kalau pesan gratis harian belum cukup.'.tr,
          ),
          AppButton(
            label: 'Lihat paket'.tr,
            icon: Iconsax.crown_1,
            size: AppButtonSize.lg,
            isExpanded: true,
            onPressed: () {
              Navigator.of(context).pop();
              Get.toNamed<void>(Routes.PLANS);
            },
          ),
        ],
      );
    }

    return Obx(() {
      final packages = controller.packages;

      if (packages.isEmpty) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Paket isi ulang belum tersedia.'.tr,
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
        );
      }

      final chosen = _chosen;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final package in packages)
            _Package(
              package: package,
              isSelected: package.slug == chosen?.slug,
              onTap: () => setState(() => _chosen = package),
            ),
          Text(
            'Kamu akan memilih cara bayar di halaman SingaPay.'.tr,
            style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
          ),
          AppButton(
            label: chosen == null
                ? 'Pilih paket token'.tr
                : 'Bayar @price'.trParams({'price': Rupiah.format(chosen.price)}),
            icon: Iconsax.lock_1,
            size: AppButtonSize.lg,
            isExpanded: true,
            onPressed: chosen == null ? null : () => Navigator.of(context).pop(chosen),
          ),
        ],
      );
    });
  }
}

class _Package extends StatelessWidget {
  const _Package({required this.package, required this.isSelected, required this.onTap});

  final AiTopUpPackage package;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final compare = package.compareAtPrice;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? AppColors.accent.withValues(alpha: 0.5) : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Iconsax.coin, size: 20, color: AppColors.onAccent),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(package.name, style: text.titleSmall),
                      Text(
                        package.description ?? '@count token'.trParams({'count': '${package.tokens}'}),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Rupiah.format(package.price), style: text.titleSmall),
                    if (compare != null)
                      Text(Rupiah.format(compare), style: muted?.copyWith(decoration: TextDecoration.lineThrough)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
