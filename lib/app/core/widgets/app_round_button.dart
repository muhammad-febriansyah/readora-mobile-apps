import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// A round button for a colored header, with an optional number on its corner.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.background,
    this.badge = 0,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  /// White at 16% unless given.
  final Color? background;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: background ?? AppColors.onPrimary.withValues(alpha: 0.16),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: SizedBox.square(dimension: 44, child: Center(child: child)),
              ),
            ),
            if (badge > 0)
              Positioned(
                top: -1,
                right: -1,
                child: IgnorePointer(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.destructive, borderRadius: AppRadius.fullAll),
                    child: Text(
                      badge > 9 ? '9+' : '$badge',
                      textScaler: TextScaler.noScaling,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
