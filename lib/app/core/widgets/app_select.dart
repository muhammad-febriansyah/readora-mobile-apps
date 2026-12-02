import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_field.dart';
import 'app_sheet.dart';

class AppOption<T> {
  const AppOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// The select of the web app. Options open in a bottom sheet, which is easier
/// to reach on a phone than a dropdown.
class AppSelect<T extends Object> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.isEnabled = true,
    this.isFilled = false,
  });

  final List<AppOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final bool isEnabled;
  final bool isFilled;

  Future<void> _open() async {
    final selected = await AppSheet.show<T>(
      title: label ?? hint ?? 'Pilih'.tr,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            ListTile(
              title: Text(option.label),
              selected: option.value == value,
              selectedColor: AppColors.onAccent,
              selectedTileColor: AppColors.accent,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
              trailing: option.value == value ? const Icon(Icons.check, size: 18) : null,
              onTap: () => Navigator.of(context).pop(option.value),
            ),
        ],
      ),
    );

    if (selected != null) {
      onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = options.where((option) => option.value == value).firstOrNull;

    return AppField(
      label: label,
      isRequired: isRequired,
      helperText: helperText,
      errorText: errorText,
      child: AppControlBox(
        hasError: errorText != null,
        isEnabled: isEnabled,
        isFilled: isFilled,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: isEnabled ? _open : null,
            borderRadius: AppRadius.fullAll,
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selected?.label ?? hint ?? 'Pilih'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: selected == null ? AppColors.mutedForeground : AppColors.foreground),
                    ),
                  ),
                  const Icon(Iconsax.arrow_down_1, size: 16, color: AppColors.mutedForeground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
