import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/home_data.dart';
import '../theme/app_colors.dart';
import '../utils/number_text.dart';
import 'app_cover.dart';
import 'app_feedback.dart';

/// A book in a list, with its author, its rating, and an action.
class AppBookTile extends StatelessWidget {
  const AppBookTile({
    super.key,
    required this.book,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.heroTag,
    this.coverWidth = 54,
    this.showsRating = true,
    this.isLast = false,
  });

  final BookItem book;
  final VoidCallback onTap;

  /// The authors unless given.
  final String? subtitle;
  final Widget? trailing;
  final String? heroTag;
  final double coverWidth;
  final bool showsRating;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final rating = book.rating;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.mutedSurface)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 14,
            children: [
              AppCover(title: book.title, url: book.coverUrl, width: coverWidth, radius: 8, heroTag: heroTag),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                    if ((subtitle ?? book.authorLine).isNotEmpty)
                      Text(subtitle ?? book.authorLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                    if (showsRating && rating != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        spacing: 4,
                        children: [
                          const Icon(Iconsax.star_1, size: 14, color: Color(0xFFB45309)),
                          Text(NumberText.decimal(rating), style: text.bodySmall),
                          if (book.ratingCount > 0) Text('(${NumberText.compact(book.ratingCount)})', style: muted),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class AppBookTileSkeleton extends StatelessWidget {
  const AppBookTileSkeleton({super.key, this.coverWidth = 54});

  final double coverWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        spacing: 14,
        children: [
          AppSkeleton(width: coverWidth, height: coverWidth * 1.5, radius: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [AppSkeleton(width: 160), AppSkeleton(width: 110, height: 12)],
            ),
          ),
        ],
      ),
    );
  }
}
