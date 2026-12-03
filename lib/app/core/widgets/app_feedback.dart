import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_card.dart';

/// Shown when a list has nothing yet.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({super.key, required this.icon, required this.title, this.description, this.action});

  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconTile(icon: icon),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: text.titleMedium),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    );
  }
}

/// A message that stays on the page, unlike a toast.
class AppAlert extends StatelessWidget {
  const AppAlert({super.key, required this.title, this.description, this.action, this.isDestructive = false});

  final String title;
  final String? description;
  final Widget? action;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = isDestructive ? AppColors.destructive : AppColors.foreground;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(isDestructive ? Iconsax.danger : Iconsax.info_circle, size: 18, color: color),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.labelLarge?.copyWith(color: color)),
                if (description != null)
                  Text(
                    description!,
                    style: text.bodyMedium?.copyWith(color: isDestructive ? color : AppColors.mutedForeground),
                  ),
                if (action != null) ...[const SizedBox(height: 12), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A placeholder block while data loads. It stays still when the reader turned
/// animations off.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, this.width, this.height = 16, this.radius = AppRadius.md});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      enabled: !MediaQuery.disableAnimationsOf(context),
      baseColor: AppColors.skeleton,
      highlightColor: AppColors.accent,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.skeleton, borderRadius: BorderRadius.circular(radius)),
      ),
    );
  }
}

/// A round photo, or the first letter of the name when there is none.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.imageUrl, this.size = 40});

  final String name;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    final fallback = Container(
      color: AppColors.accent,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.onAccent, fontSize: size * 0.4),
      ),
    );

    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: imageUrl == null
              ? fallback
              : Image.network(imageUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
        ),
      ),
    );
  }
}
