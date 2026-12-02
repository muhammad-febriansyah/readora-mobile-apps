import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// A card for picking several options, meant for [AppChoiceGrid].
class AppChoiceCard extends StatelessWidget {
  const AppChoiceCard({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;

  /// Draws the icon, and tints the tile behind it.
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180);

    return MergeSemantics(
      child: Semantics(
        checked: isSelected,
        child: AnimatedContainer(
          duration: duration,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : AppColors.card,
            borderRadius: AppRadius.lgAll,
            // The width stays the same, so selecting never moves the content.
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1.5),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.lgAll,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Color.alphaBlend(color.withValues(alpha: 0.12), AppColors.card),
                            borderRadius: AppRadius.mdAll,
                          ),
                          child: Icon(icon, size: 20, color: color),
                        ),
                        AnimatedOpacity(
                          duration: duration,
                          opacity: isSelected ? 1 : 0,
                          child: const Icon(Iconsax.tick_circle, size: 22, color: AppColors.primary),
                        ),
                      ],
                    ),
                    Text(
                      label,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        textStyle: Theme.of(context).textTheme.labelLarge,
                        height: 1.35,
                        color: isSelected ? AppColors.onAccent : AppColors.foreground,
                      ),
                    ),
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

/// Equal columns. Cards of one row share the height of the tallest, so large
/// text never overflows.
class AppChoiceGrid extends StatelessWidget {
  const AppChoiceGrid({super.key, required this.children});

  static const _gap = 12.0;
  static const _minColumnWidth = 150.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + _gap) / (_minColumnWidth + _gap)).floor().clamp(2, 4);

        return Column(
          spacing: _gap,
          children: [
            for (var start = 0; start < children.length; start += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    for (var index = start; index < start + columns; index++)
                      Expanded(child: index < children.length ? children[index] : const SizedBox.shrink()),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
