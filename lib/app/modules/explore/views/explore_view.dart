import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/category_icon.dart';
import '../../../core/utils/number_text.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/explore_data.dart';
import '../../../data/models/home_data.dart';
import '../controllers/explore_controller.dart';
import 'widgets/author_avatar.dart';

/// Topics as chips on the green, the most rated books ranked, then authors
/// and rows of books.
class ExploreView extends GetView<ExploreController> {
  const ExploreView({super.key});

  /// Topics shown as chips; the last chip opens all of them.
  static const _shownTopics = 6;

  /// Books in the ranked list; the full list is one tap away.
  static const _ranked = 4;

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      greenHeight: 200,
      onRefresh: controller.reload,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageTitle(title: 'Jelajah'.tr),
          const SizedBox(height: 10),
          _SearchButton(onTap: controller.openSearch),
          const SizedBox(height: 16),
          Obx(() {
            final topics = controller.data.value?.topics;

            return topics == null || topics.isEmpty
                ? const SizedBox(height: 40)
                : _TopicChips(
                    topics: topics.take(_shownTopics).toList(),
                    hasMore: topics.length > _shownTopics,
                    onTap: controller.openTopic,
                    onMore: controller.openTopics,
                  );
          }),
          const SizedBox(height: 14),
        ],
      ),
      children: [
        Obx(() {
          final data = controller.data.value;
          final error = controller.error.value;

          if (data == null) {
            return error == null
                ? const _Skeleton()
                : AppPageCard(
                    child: AppLoadError(message: error, onRetry: controller.load),
                  );
          }

          if (data.isEmpty) {
            return AppPageCard(
              child: AppEmptyState(
                icon: Iconsax.book_1,
                title: 'Belum ada buku'.tr,
                description: 'Buku dalam bahasa ini akan muncul di sini.'.tr,
              ),
            );
          }

          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _sections(context, data));
        }),
      ],
    );
  }

  List<Widget> _sections(BuildContext context, ExploreData data) => [
    if (data.popular.isNotEmpty)
      AppPageCard(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionTitle(
              title: 'Paling banyak dinilai'.tr,
              action: 'Lihat semua'.tr,
              onAction: () => controller.openList(BookListFilter(title: 'Paling banyak dinilai'.tr, sort: 'popular')),
            ),
            for (final (index, book) in data.popular.take(_ranked).indexed)
              _RankedBook(
                rank: index + 1,
                book: book,
                isFirst: index == 0,
                onTap: () => controller.openBook(BookOpening(book: book)),
              ),
          ],
        ),
      ),
    if (data.authors.isNotEmpty) ...[
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
        child: AppSectionTitle(title: 'Penulis'.tr, action: 'Lihat semua'.tr, onAction: controller.openAuthors),
      ),
      _Authors(authors: data.authors, onTap: controller.openAuthor),
    ],
    if (data.audio.isNotEmpty)
      AppBookRow(
        title: 'Bisa didengar'.tr,
        books: data.audio,
        showsNames: true,
        onOpen: controller.openBook,
        onSeeAll: () => controller.openList(BookListFilter(title: 'Bisa didengar'.tr, sort: 'popular', hasAudio: true)),
      ),
    if (data.free.isNotEmpty)
      AppBookRow(
        title: 'Gratis dibaca'.tr,
        books: data.free,
        showsNames: true,
        onOpen: controller.openBook,
        onSeeAll: () => controller.openList(BookListFilter(title: 'Gratis dibaca'.tr, sort: 'popular', access: 'free')),
      ),
    if (data.newest.isNotEmpty)
      AppBookRow(
        title: 'Terbaru'.tr,
        books: data.newest,
        showsNames: true,
        onOpen: controller.openBook,
        onSeeAll: () => controller.openList(BookListFilter(title: 'Terbaru'.tr, sort: 'newest')),
      ),
  ];
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        button: true,
        label: 'Cari buku'.tr,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: AppColors.card,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  spacing: 10,
                  children: [
                    const Icon(Iconsax.search_normal_1, size: 20, color: AppColors.mutedForeground),
                    Expanded(
                      child: Text(
                        'Judul atau penulis'.tr,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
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

/// Topics as tinted chips in a row that scrolls, then one chip for all of them.
class _TopicChips extends StatelessWidget {
  const _TopicChips({required this.topics, required this.hasMore, required this.onTap, required this.onMore});

  final List<Topic> topics;
  final bool hasMore;
  final ValueChanged<Topic> onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final (index, topic) in topics.indexed)
            _Chip(
              label: topic.name,
              icon: CategoryIcon.of(topic.name),
              color: CategoryIcon.colorAt(index),
              onTap: () => onTap(topic),
            ),
          if (hasMore) _Chip(label: 'Semua topik'.tr, icon: Iconsax.category, onTap: onMore),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.icon, required this.onTap, this.color});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// Null for the chip that opens every topic, which stays see-through.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    // Dark enough to read on the tint of the same color.
    final ink = color == null ? AppColors.onPrimary : Color.lerp(color, AppColors.foreground, 0.35)!;

    return Material(
      color: color == null ? AppColors.onPrimary.withValues(alpha: 0.16) : Color.lerp(color, AppColors.card, 0.89),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 7,
              children: [
                Icon(icon, size: 17, color: ink),
                Text(
                  label,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One book of the ranked list: its place, cover, names, and rating.
class _RankedBook extends StatelessWidget {
  const _RankedBook({required this.rank, required this.book, required this.isFirst, required this.onTap});

  /// The top three get the green number.
  static const _podium = 3;

  final int rank;
  final BookItem book;
  final bool isFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rating = book.rating;

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: isFirst ? null : const Border(top: BorderSide(color: AppColors.mutedSurface)),
          ),
          child: Row(
            spacing: 14,
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '$rank',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: rank <= _podium ? AppColors.primary : AppColors.mutedForeground.withValues(alpha: 0.5),
                  ),
                ),
              ),
              AppCover(title: book.title, url: book.coverUrl, width: 44, radius: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                    if (book.authorLine.isNotEmpty)
                      Text(
                        book.authorLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                      ),
                  ],
                ),
              ),
              if (rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    const Icon(Iconsax.star_1, size: 14, color: Color(0xFFB45309)),
                    Text(NumberText.decimal(rating), style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Authors extends StatelessWidget {
  const _Authors({required this.authors, required this.onTap});

  final List<AuthorItem> authors;
  final ValueChanged<AuthorItem> onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Builder(
        builder: (context) => SizedBox(
          height: 80 + MediaQuery.textScalerOf(context).scale(36),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: authors.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final author = authors[index];

              return MergeSemantics(
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(author),
                    child: SizedBox(
                      width: 72,
                      child: Column(
                        spacing: 6,
                        children: [
                          AuthorAvatar(
                            name: author.name,
                            photoUrl: author.photoUrl,
                            covers: author.covers,
                            position: index,
                            size: 64,
                          ),
                          Text(
                            author.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelSmall?.copyWith(height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat jelajah'.tr,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                AppSkeleton(width: 170, height: 18),
                _RankSkeleton(),
                _RankSkeleton(),
                _RankSkeleton(),
                _RankSkeleton(),
              ],
            ),
          ),
          Padding(padding: EdgeInsets.fromLTRB(20, 28, 20, 14), child: AppSkeleton(width: 120, height: 18)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 14,
              children: [
                AppSkeleton(width: 64, height: 70, radius: 16),
                AppSkeleton(width: 64, height: 70, radius: 16),
                AppSkeleton(width: 64, height: 70, radius: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankSkeleton extends StatelessWidget {
  const _RankSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      spacing: 14,
      children: [
        AppSkeleton(width: 22, height: 22, radius: 6),
        AppSkeleton(width: 44, height: 66, radius: 6),
        Expanded(child: AppSkeleton(height: 16)),
      ],
    );
  }
}
