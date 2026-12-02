import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';

/// Label, control, helper text, and error, in the order the web forms use.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.child,
    this.label,
    this.isRequired = false,
    this.helperText,
    this.errorText,
  });

  final Widget child;
  final String? label;
  final bool isRequired;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (label != null) _label(context),
        child,
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Text(errorText!, style: text.bodyMedium?.copyWith(color: AppColors.destructive)),
          )
        else if (helperText != null)
          Text(helperText!, style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground)),
      ],
    );
  }

  Widget _label(BuildContext context) => Text.rich(
    TextSpan(
      text: label,
      children: [
        if (isRequired)
          TextSpan(
            text: ' *',
            semanticsLabel: ' ${'(wajib diisi)'.tr}',
            style: const TextStyle(color: AppColors.destructive),
          ),
      ],
    ),
    style: Theme.of(context).textTheme.labelLarge,
  );
}

/// The border, light shadow, and focus ring shared by inputs and selects.
class AppControlBox extends StatelessWidget {
  const AppControlBox({
    super.key,
    required this.child,
    this.isFocused = false,
    this.hasError = false,
    this.isEnabled = true,
    this.isMultiline = false,
    this.isFilled = false,
  });

  final Widget child;
  final bool isFocused;
  final bool hasError;
  final bool isEnabled;

  /// Text areas use the card radius because a pill cannot hold several lines.
  final bool isMultiline;

  /// The borderless look of the web login card, for controls on a white card.
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? AppColors.destructive
        : isFocused
        ? AppColors.primary
        : isFilled
        ? AppColors.border.withValues(alpha: 0)
        : AppColors.border;

    return Opacity(
      opacity: isEnabled ? 1 : 0.5,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isFilled ? AppColors.background : AppColors.card,
          borderRadius: BorderRadius.circular(isMultiline ? AppRadius.lg : AppRadius.full),
          border: Border.all(color: borderColor),
          boxShadow: isFocused
              ? AppShadows.focus(hasError: hasError)
              : isFilled
              ? null
              : AppShadows.xs,
        ),
        child: child,
      ),
    );
  }
}
