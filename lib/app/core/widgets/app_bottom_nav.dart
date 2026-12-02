import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';

class AppNavItem {
  const AppNavItem({required this.label, required this.icon, required this.activeIcon});

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// A floating white pill with a round button in the middle. Pages scroll behind
/// it, so lists need the bottom inset from `AppInsets.page`.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.selectedIndex, required this.onSelected})
    : assert(items.length % 2 == 1, 'The middle button needs an odd number of items.');

  static const height = 72.0;
  static const _centerSize = 60.0;
  static const _sideMargin = 16.0;
  static const _bottomMargin = 8.0;

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final center = items.length ~/ 2;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: _bottomMargin),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _sideMargin),
          child: Align(
            heightFactor: 1,
            child: Container(
              height: height,
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: AppRadius.fullAll,
                boxShadow: AppShadows.floating,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      for (final (index, item) in items.indexed)
                        if (index == center)
                          _CenterButton(item: item, isSelected: index == selectedIndex, onTap: () => onSelected(index))
                        else
                          Expanded(
                            child: _SideItem(
                              item: item,
                              isSelected: index == selectedIndex,
                              onTap: () => onSelected(index),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({required this.item, required this.isSelected, required this.onTap});

  final AppNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.mutedForeground;

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        highlightColor: Colors.transparent,
        splashColor: AppColors.accent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 2,
          children: [
            Icon(isSelected ? item.activeIcon : item.icon, size: 24, color: color),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  height: 1.4,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.item, required this.isSelected, required this.onTap});

  final AppNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        child: DecoratedBox(
          decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.centerButton),
          child: Material(
            color: AppColors.primary,
            shape: CircleBorder(side: BorderSide(color: isSelected ? AppColors.accent : AppColors.primary, width: 4)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox.square(
                dimension: AppBottomNav._centerSize,
                child: Icon(isSelected ? item.activeIcon : item.icon, size: 26, color: AppColors.onPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
