import 'package:get/get.dart' show Get, Inst, Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../services/language_service.dart';
import '../services/site_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_flag.dart';
import 'app_round_button.dart';
import 'app_sheet.dart';

/// The flag of the current language. A tap opens the list of languages.
class AppLanguageButton extends StatelessWidget {
  const AppLanguageButton({super.key, this.background});

  final Color? background;

  @override
  Widget build(BuildContext context) {
    final service = Get.find<LanguageService>();

    return Obx(() {
      final language = service.current.value;

      return AppRoundButton(
        tooltip: 'Ganti bahasa, sekarang @language'.trParams({'language': language.label}),
        background: background,
        onTap: AppLanguageSheet.show,
        child: AppFlag(language: language),
      );
    });
  }
}

abstract final class AppLanguageSheet {
  static Future<void> show() => AppSheet.show<void>(
    title: 'Bahasa'.tr,
    builder: (context) => AppLanguageList(onSelected: () => Navigator.of(context).pop()),
  );
}

/// The languages the admin enabled, after the option that follows the phone.
class AppLanguageList extends StatelessWidget {
  const AppLanguageList({super.key, this.onSelected});

  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final service = Get.find<LanguageService>();
    final enabled = Get.find<SiteService>().settings.value.languages;

    Future<void> choose(AppLanguage? language) async {
      onSelected?.call();
      await service.choose(language);
    }

    return Obx(() {
      final current = service.current.value;
      final followsSystem = service.followsSystem;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(
            'Berlaku untuk tampilan dan isi buku.'.tr,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 2),
          _Option(
            leading: const Icon(Iconsax.mobile, size: 22, color: AppColors.foreground),
            label: 'Ikuti bahasa HP'.tr,
            isSelected: followsSystem,
            onTap: () => choose(null),
          ),
          for (final language in AppLanguage.values)
            if (enabled.contains(language.code) || language == current)
              _Option(
                leading: AppFlag(language: language, size: 28),
                label: language.label,
                isSelected: !followsSystem && language == current,
                onTap: () => choose(language),
              ),
        ],
      );
    });
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.leading, required this.label, required this.isSelected, required this.onTap});

  final Widget leading;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        child: Material(
          color: isSelected ? AppColors.accent : AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.lgAll,
            side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  spacing: 14,
                  children: [
                    SizedBox(width: 28, child: Center(child: leading)),
                    Expanded(child: Text(label, style: Theme.of(context).textTheme.labelLarge)),
                    if (isSelected) const Icon(Iconsax.tick_circle, size: 22, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
