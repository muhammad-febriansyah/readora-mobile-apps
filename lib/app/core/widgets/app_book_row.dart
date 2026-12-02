import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../data/models/book_detail.dart';
import '../../data/models/home_data.dart';
import '../theme/app_colors.dart';
import 'app_cover.dart';

/// Covers that scroll sideways under a title.
class AppBookRow extends StatelessWidget {
  const AppBookRow({
    super.key,
    required this.title,
    required this.books,
    required this.onOpen,
    this.onSeeAll,
    this.showsNames = false,
  });

  static const _gutter = 20.0;
  static const _coverWidth = 108.0;

  final String title;
  final List<BookItem> books;
  final ValueChanged<BookOpening> onOpen;
  final VoidCallback? onSeeAll;

  /// The title and author under each cover.
  final bool showsNames;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(_gutter, 20, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                ),
              ),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: Semantics(
                    label: 'Lihat semua @title'.trParams({'title': title}),
                    excludeSemantics: true,
                    child: Text('Lihat semua'.tr),
                  ),
                )
              else
                // Keeps the height of titles with a button.
                const SizedBox(height: 48),
            ],
          ),
        ),
        SizedBox(
          height: _coverWidth * 1.5 + (showsNames ? MediaQuery.textScalerOf(context).scale(42) + 8 : 0),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _gutter),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final book = books[index];
              // The same book can be in several rows of a page.
              final heroTag = '$title/${book.slug}';

              return Semantics(
                button: true,
                child: GestureDetector(
                  onTap: () => onOpen(BookOpening(book: book, heroTag: heroTag)),
                  child: showsNames
                      ? _named(context, book, heroTag)
                      : AppCover(title: book.title, url: book.coverUrl, width: _coverWidth, heroTag: heroTag),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _named(BuildContext context, BookItem book, String heroTag) {
    final text = Theme.of(context).textTheme;

    return SizedBox(
      width: _coverWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCover(title: book.title, url: book.coverUrl, width: _coverWidth, heroTag: heroTag),
          const SizedBox(height: 8),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(height: 1.35),
          ),
          Text(
            book.authorLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall?.copyWith(height: 1.35, color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}
