import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, destructive, link }

enum AppButtonSize {
  sm(40, 12),
  md(48, 16),
  lg(52, 24);

  const AppButtonSize(this.height, this.padding);

  final double height;
  final double padding;
}

/// The pill button of the web app.
///
/// A null [onPressed] disables it and [isLoading] blocks repeated taps.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.icon,
    this.leading,
    this.isLoading = false,
    this.isExpanded = false,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// Shown instead of [icon], for marks that keep their own colors.
  final Widget? leading;
  final bool isLoading;
  final bool isExpanded;

  /// Replaces the green of primary and link buttons, for a page with its own color.
  final Color? color;

  bool get _hasShadow => variant != AppButtonVariant.ghost && variant != AppButtonVariant.link;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (variant) {
      AppButtonVariant.primary => (color ?? AppColors.primary, AppColors.onPrimary),
      AppButtonVariant.secondary => (AppColors.secondary, AppColors.onSecondary),
      AppButtonVariant.outline => (AppColors.background, AppColors.foreground),
      AppButtonVariant.ghost => (Colors.transparent, AppColors.foreground),
      AppButtonVariant.destructive => (AppColors.destructive, AppColors.onPrimary),
      AppButtonVariant.link => (Colors.transparent, color ?? AppColors.primary),
    };
    final isEnabled = onPressed != null && !isLoading;

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: const StadiumBorder(), shadows: _hasShadow ? AppShadows.xs : null),
        child: TextButton(
          onPressed: isEnabled ? onPressed : null,
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(background),
            foregroundColor: WidgetStatePropertyAll(foreground),
            overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: 0.1)),
            elevation: const WidgetStatePropertyAll(0),
            shape: const WidgetStatePropertyAll(StadiumBorder()),
            side: variant == AppButtonVariant.outline
                ? const WidgetStatePropertyAll(BorderSide(color: AppColors.border))
                : null,
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: size.padding)),
            minimumSize: WidgetStatePropertyAll(Size(isExpanded ? double.infinity : 0, size.height)),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.labelLarge),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (isLoading)
                SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: foreground))
              else if (leading != null)
                leading!
              else if (icon != null)
                Icon(icon, size: 18),
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round button that only holds an icon. [tooltip] is read by screen readers.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.hasBackground = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool hasBackground;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 20,
      style: IconButton.styleFrom(
        backgroundColor: hasBackground ? AppColors.card : Colors.transparent,
        foregroundColor: AppColors.foreground,
        minimumSize: const Size.square(48),
      ),
      icon: Icon(icon),
    );
  }
}
