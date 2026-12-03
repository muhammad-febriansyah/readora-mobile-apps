import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/reading_activity.dart';

/// One book of one day, with how far the reader is now.
class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.item, required this.onTap});

  final ActivityItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final chapter = item.chapterPosition;
    final details = [
      if (item.isCompleted)
        'Selesai'.tr
      else if (item.isListening)
        'Audio'.tr
      else if (chapter != null)
        'Bab @number'.trParams({'number': '$chapter'}),
      DateText.length(item.seconds),
      DateText.time(item.lastAt),
    ].join(', ');

    return Semantics(
      button: true,
      label: '${item.book.title}, $details',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              AppCover(title: item.book.title, url: item.book.coverUrl, width: 46, radius: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                    const SizedBox(height: 2),
                    Row(
                      spacing: 5,
                      children: [
                        Icon(
                          item.isListening ? Iconsax.headphone : Iconsax.book_1,
                          size: 14,
                          color: AppColors.mutedForeground,
                        ),
                        Expanded(
                          child: Text(
                            details,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                          ),
                        ),
                      ],
                    ),
                    if (!item.isCompleted) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: AppRadius.fullAll,
                        child: LinearProgressIndicator(
                          value: item.percent / 100,
                          minHeight: 4,
                          color: AppColors.primary,
                          backgroundColor: AppColors.mutedSurface,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: item.isCompleted ? AppColors.accent : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: item.isCompleted
                    ? const Icon(Iconsax.tick_circle, size: 18, color: AppColors.onAccent)
                    : const Icon(Icons.play_arrow_rounded, size: 21, color: AppColors.onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActivityTileSkeleton extends StatelessWidget {
  const ActivityTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        spacing: 14,
        children: [
          AppSkeleton(width: 46, height: 69, radius: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [AppSkeleton(width: 150), AppSkeleton(width: 190, height: 12)],
            ),
          ),
        ],
      ),
    );
  }
}
