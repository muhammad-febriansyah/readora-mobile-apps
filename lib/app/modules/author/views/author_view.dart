import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/number_text.dart';
import '../../../core/utils/simple_html.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/explore_data.dart';
import '../../../data/models/home_data.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../explore/views/widgets/author_avatar.dart';
import '../controllers/author_controller.dart';

class AuthorView extends StatefulWidget {
  const AuthorView({super.key});

  @override
  State<AuthorView> createState() => _AuthorViewState();
}

class _AuthorViewState extends State<AuthorView> {
  static const _shortBio = 220;

  final _tag = UniqueKey().toString();
  late final AuthorController _controller;

  @override
  void initState() {
    super.initState();
    final opening = Get.arguments;
    _controller = Get.put(
      AuthorController(
        slug: Get.parameters['slug'] ?? '',
        books: BookRepository(Get.find()),
        catalog: CatalogRepository(Get.find()),
        opening: opening is AuthorItem ? opening : null,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<AuthorController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      statusBar: SystemUiOverlayStyle.dark,
      greenHeight: 380,
      backdrop: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            // The overscroll above the page keeps the first color.
            stops: [0.5, 1],
            colors: [Color(0xFFE9DDCF), AppColors.background],
          ),
        ),
      ),
      onRefresh: _controller.reload,
      onEnd: _controller.loadMore,
      header: AppPageBar(title: '', color: AppColors.foreground, buttonColor: AppColors.card.withValues(alpha: 0.7)),
      children: [
        Obx(() {
          final author = _controller.author.value;
          final error = _controller.error.value;

          if (error != null) {
            return AppPageCard(
              top: 16,
              child: AppLoadError(message: error, onRetry: _controller.load),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (author != null) _Name(author: author) else const _NameSkeleton(),
              if (author?.bio case final bio?) _bio(context, bio),
              _books(context),
            ],
          );
        }),
      ],
    );
  }

  Widget _bio(BuildContext context, String html) {
    final text = Theme.of(context).textTheme;
    final bio = SimpleHtml.toText(html);
    final isLong = bio.length > _shortBio + 40;
    final isWhole = _controller.showsWholeBio.value || !isLong;

    return AppPageCard(
      top: 4,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(title: 'Tentang penulis'.tr),
          const SizedBox(height: 6),
          Text(
            isWhole ? bio : '${bio.substring(0, _shortBio).trimRight()}…',
            style: text.bodySmall?.copyWith(fontSize: 13, height: 1.6, color: const Color(0xFF333333)),
          ),
          if (isLong)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _controller.showsWholeBio.toggle,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 40),
                  textStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                child: Text(isWhole ? 'Lebih sedikit'.tr : 'Selengkapnya'.tr),
              ),
            )
          else
            const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _books(BuildContext context) {
    final list = _controller.list.value;

    return AppPageCard(
      top: 12,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(title: 'Bukunya'.tr),
          const SizedBox(height: 4),
          if (list == null)
            for (var row = 0; row < 3; row++) const _BookRowSkeleton()
          else if (list.items.isEmpty)
            AppEmptyState(icon: Iconsax.book_1, title: 'Belum ada buku'.tr)
          else ...[
            for (final (index, book) in list.items.indexed)
              _BookRow(
                key: ValueKey(book.slug),
                book: book,
                heroTag: _controller.heroTag(book),
                isFirst: index == 0,
                onTap: () => _controller.open(book),
              ),
            if (_controller.isLoadingMore.value) const AppLoadingMore(),
          ],
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.foreground),
      ),
    );
  }
}

/// A book of the author: cover, title, author, rating, and topic.
class _BookRow extends StatelessWidget {
  const _BookRow({super.key, required this.book, required this.heroTag, required this.isFirst, required this.onTap});

  final BookItem book;
  final String heroTag;
  final bool isFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final rating = book.rating;
    final category = book.categoryName;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: isFirst ? null : const Border(top: BorderSide(color: AppColors.mutedSurface)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                spacing: 12,
                children: [
                  ExcludeSemantics(
                    child: AppCover(title: book.title, url: book.coverUrl, width: 46, radius: 6, heroTag: heroTag),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                        if (book.authors.isNotEmpty)
                          Text(book.authorLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                        if (rating != null || category != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              spacing: 4,
                              children: [
                                if (rating != null) ...[
                                  const Icon(Iconsax.star_1, size: 13, color: Color(0xFFB45309)),
                                  Text(NumberText.decimal(rating), style: muted),
                                ],
                                if (category != null)
                                  Flexible(
                                    child: Text(
                                      rating == null ? category : '· $category',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookRowSkeleton extends StatelessWidget {
  const _BookRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          AppSkeleton(width: 46, height: 69, radius: 6),
          Expanded(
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

class _Name extends StatelessWidget {
  const _Name({required this.author});

  final AuthorItem author;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      child: Column(
        children: [
          // Covers stand on the page itself; a photo gets a white tile.
          AuthorAvatar(
            name: author.name,
            photoUrl: author.photoUrl,
            covers: author.covers,
            size: author.photoUrl == null && author.covers.isNotEmpty ? 170 : 104,
            position: 1,
            background: author.photoUrl == null && author.covers.isNotEmpty ? Colors.transparent : AppColors.card,
          ),
          const SizedBox(height: 12),
          Text(
            author.name,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: AppColors.foreground,
            ),
          ),
          Text(
            '@count buku'.trParams({'count': '${author.booksCount}'}),
            style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

class _NameSkeleton extends StatelessWidget {
  const _NameSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 18),
      child: Column(
        spacing: 12,
        children: [
          AppSkeleton(width: 104, height: 114, radius: 25),
          AppSkeleton(width: 180, height: 24),
          AppSkeleton(width: 70, height: 14),
        ],
      ),
    );
  }
}
