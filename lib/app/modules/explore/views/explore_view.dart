import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/explore_data.dart';
import '../controllers/explore_controller.dart';
import 'widgets/author_avatar.dart';
import 'widgets/topic_tile.dart';

/// Topics, rows of books, and authors.
class ExploreView extends GetView<ExploreController> {
  const ExploreView({super.key});

  static const _shownTopics = 4;

  @override
  Widget build(BuildContext context) {
    return AppGreenPage(
      greenHeight: 172,
      onRefresh: controller.reload,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageTitle(title: 'Jelajah'.tr),
          const SizedBox(height: 10),
          _SearchButton(onTap: controller.openSearch),
          const SizedBox(height: 20),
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
    if (data.topics.isNotEmpty)
      AppPageCard(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            AppSectionTitle(
              title: 'Topik'.tr,
              action: '@count topik'.trParams({'count': '${data.topics.length}'}),
              onAction: controller.openTopics,
            ),
            TopicGrid(topics: data.topics.take(_shownTopics).toList(), onTap: controller.openTopic),
          ],
        ),
      ),
    if (data.popular.isNotEmpty)
      AppBookRow(
        title: 'Paling banyak dinilai'.tr,
        books: data.popular,
        showsNames: true,
        onOpen: controller.openBook,
        onSeeAll: () => controller.openList(BookListFilter(title: 'Paling banyak dinilai'.tr, sort: 'popular')),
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
              spacing: 12,
              children: [
                AppSkeleton(width: 80, height: 18),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(child: AppSkeleton(height: 86, radius: 18)),
                    Expanded(child: AppSkeleton(height: 86, radius: 18)),
                  ],
                ),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(child: AppSkeleton(height: 86, radius: 18)),
                    Expanded(child: AppSkeleton(height: 86, radius: 18)),
                  ],
                ),
              ],
            ),
          ),
          Padding(padding: EdgeInsets.fromLTRB(20, 28, 20, 14), child: AppSkeleton(width: 170, height: 18)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 14,
              children: [
                AppSkeleton(width: 108, height: 162, radius: 10),
                AppSkeleton(width: 108, height: 162, radius: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
