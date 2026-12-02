import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';

/// The first four covers of a playlist in a square, empty tiles for the rest.
class PlaylistCollage extends StatelessWidget {
  const PlaylistCollage({super.key, required this.books, this.size = 120});

  final List<BookItem> books;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cell = size / 2;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x55000000), offset: Offset(0, 18), blurRadius: 30, spreadRadius: -18),
          ],
        ),
        child: books.isEmpty
            ? const Icon(Iconsax.music_playlist, size: 36, color: AppColors.primary)
            : Column(
                children: [
                  for (final row in [0, 2])
                    Row(
                      children: [
                        for (final index in [row, row + 1]) _cell(index, cell),
                      ],
                    ),
                ],
              ),
      ),
    );
  }

  Widget _cell(int index, double cell) {
    return SizedBox.square(
      dimension: cell,
      child: index < books.length
          ? ClipRect(
              child: OverflowBox(
                maxHeight: cell * 1.5,
                alignment: const Alignment(0, -0.4),
                child: AppCover(title: books[index].title, url: books[index].coverUrl, width: cell, radius: 0),
              ),
            )
          : ColoredBox(color: index == 1 || index == 2 ? AppColors.skeleton : AppColors.accent),
    );
  }
}
