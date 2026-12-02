import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

enum AppBadgeVariant {
  primary(AppColors.primary, AppColors.onPrimary),
  accent(AppColors.accent, AppColors.onAccent),
  secondary(AppColors.secondary, AppColors.onSecondary),
  outline(Color(0x00000000), AppColors.foreground),
  success(AppColors.success, AppColors.onSuccess),
  warning(AppColors.warning, AppColors.onWarning),
  danger(AppColors.error, AppColors.onError),
  info(AppColors.info, AppColors.onInfo),
  neutral(AppColors.neutral, AppColors.onNeutral);

  const AppBadgeVariant(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

/// A small status label.
class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.label, this.variant = AppBadgeVariant.accent, this.icon});

  final String label;
  final AppBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: variant.background,
        borderRadius: AppRadius.fullAll,
        border: Border.all(
          color: variant == AppBadgeVariant.outline ? AppColors.border : variant.background.withValues(alpha: 0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 12, color: variant.foreground),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: variant.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// A category or filter chip: white at rest, primary when selected.
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.primary : AppColors.card,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: isSelected ? AppColors.onPrimary : AppColors.foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
