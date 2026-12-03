import 'package:get/get.dart' show Get, GetNavigation, Trans;
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_scroll_behavior.dart';
import 'app_button.dart';

/// Dialogs that need no context, so controllers can open them.
abstract final class AppDialog {
  /// Asks before an action. Returns true only when the reader confirms.
  static Future<bool> confirm({
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
  }) async {
    final isConfirmed = await showDialog<bool>(
      context: Get.context!,
      builder: (context) {
        final text = Theme.of(context).textTheme;

        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 512),
            child: AppScrollOnlyIfNeeded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, textAlign: TextAlign.center, style: text.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: confirmLabel ?? 'Lanjutkan'.tr,
                      variant: isDestructive ? AppButtonVariant.destructive : AppButtonVariant.primary,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: cancelLabel ?? 'Batal'.tr,
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    return isConfirmed ?? false;
  }
}
