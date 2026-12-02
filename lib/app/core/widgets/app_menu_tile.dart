import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_card.dart';

/// A group of rows in one card, as on the profile page.
class AppMenuCard extends StatelessWidget {
  const AppMenuCard({super.key, required this.children});

  final List<AppMenuTile> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(children: children),
  );
}

class AppMenuTile extends StatelessWidget {
  const AppMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.value,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  /// A short text before the arrow.
  final String? value;

  /// A number that wants attention.
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.destructive : AppColors.foreground;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          spacing: 12,
          children: [
            Icon(icon, size: 20, color: color),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color)),
            ),
            if (value case final value?)
              Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground)),
            if (badge > 0)
              Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.destructive, borderRadius: AppRadius.fullAll),
                child: Text(
                  badge > 9 ? '9+' : '$badge',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onPrimary),
                ),
              ),
            const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }
}
