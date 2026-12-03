import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/home_data.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../controllers/book_list_controller.dart';
import 'widgets/book_filter_sheet.dart';

const _gutter = 20.0;
const _columnGap = 12.0;
const _rowGap = 18.0;

/// Books of a topic, or of a row on another page, as a grid of covers.
class BookListView extends StatefulWidget {
  const BookListView({super.key});

  @override
  State<BookListView> createState() => _BookListViewState();
}

class _BookListViewState extends State<BookListView> {
  final _tag = UniqueKey().toString();
  late final BookListController _controller;

  @override
  void initState() {
    super.initState();
    final filter = Get.arguments;
    _controller = Get.put(
      BookListController(
        filter: filter is BookListFilter ? filter : BookListFilter(title: 'Semua buku'.tr),
        books: BookRepository(Get.find()),
        catalog: CatalogRepository(Get.find()),
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<BookListController>(tag: _tag);
    super.dispose();
  }

  Future<void> _openFilter() async {
    final chosen = await BookFilterSheet.show(_controller.options.value);

    if (chosen != null) {
      _controller.apply(chosen);
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical && notification.metrics.extentAfter < 400) {
      _controller.loadMore();
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: Obx(
                    () => AppPageBar(
                      title: _controller.title,
                      color: AppColors.foreground,
                      buttonColor: AppColors.card,
                      action: AppRoundButton(
                        tooltip: 'Cari buku'.tr,
                        background: AppColors.card,
                        onTap: _controller.openSearch,
                        child: const Icon(Iconsax.search_normal_1, size: 20, color: AppColors.foreground),
                      ),
                    ),
                  ),
                ),
                Obx(() {
                  final subTopics = _controller.topic.value?.subTopics ?? const [];

                  return subTopics.isEmpty ? const SizedBox(height: 8) : _SubTopics(controller: _controller);
                }),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: AppRefresh(
                      onRefresh: _controller.reload,
                      builder: (context, physics) => Obx(
                        () => CustomScrollView(
                          physics: physics,
                          slivers: [
                            ..._content(context),
                            // Keeps the last covers clear of the floating button.
                            SliverToBoxAdapter(child: SizedBox(height: bottom + 96)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: _gutter,
              right: _gutter,
              bottom: bottom + 20,
              child: Center(
                child: Obx(() {
                  final options = _controller.options.value;
                  final filters = [if (options.access != null) 1, if (options.hasAudio) 1].length;

                  return _FilterButton(count: filters, onTap: _openFilter);
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final list = _controller.list.value;
    final error = _controller.error.value;

    if (list == null && error != null) {
      return [
        SliverToBoxAdapter(
          child: AppLoadError(message: error, onRetry: _controller.load),
        ),
      ];
    }

    if (list == null) {
      return [
        SliverToBoxAdapter(
          child: Semantics(
            label: 'Memuat buku'.tr,
            child: const Padding(
              padding: EdgeInsets.fromLTRB(_gutter, 4, _gutter, 0),
              child: Column(
                spacing: _rowGap,
                children: [
                  Row(
                    spacing: _columnGap,
                    children: [
                      Expanded(child: _CellSkeleton()),
                      Expanded(child: _CellSkeleton()),
                    ],
                  ),
                  Row(
                    spacing: _columnGap,
                    children: [
                      Expanded(child: _CellSkeleton()),
                      Expanded(child: _CellSkeleton()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    if (list.items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: AppEmptyState(
            icon: Iconsax.book_1,
            title: 'Tidak ada buku yang cocok'.tr,
            description: 'Coba topik atau saringan lain.'.tr,
            action: AppButton(
              label: 'Ubah saringan'.tr,
              icon: Iconsax.filter,
              variant: AppButtonVariant.outline,
              onPressed: _openFilter,
            ),
          ),
        ),
      ];
    }

    final text = Theme.of(context).textTheme;

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_gutter, 4, _gutter, 12),
          child: Text(
            [
              '@count buku'.trParams({'count': '${list.total}'}),
              BookFilterSheet.sortLabel(_controller.options.value.sort),
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
          ),
        ),
      ),
      _grid(context, list.items.length, (_, index) {
        final book = list.items[index];

        return _BookCell(
          key: ValueKey(book.slug),
          book: book,
          heroTag: _controller.heroTag(book),
          onTap: () => _controller.open(book),
          onSave: () => _controller.toggleSaved(book),
        );
      }),
      if (_controller.isLoadingMore.value) const SliverToBoxAdapter(child: AppLoadingMore()),
    ];
  }

  /// Two columns of covers with room for a title and an author at any text size.
  Widget _grid(BuildContext context, int count, IndexedWidgetBuilder builder) {
    final width = (MediaQuery.sizeOf(context).width - _gutter * 2 - _columnGap) / 2;
    final scaler = MediaQuery.textScalerOf(context);

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: _columnGap,
          mainAxisSpacing: _rowGap,
          mainAxisExtent: width * 1.5 + 8 + scaler.scale(13) * 1.4 + scaler.scale(11) * 1.4 + 4,
        ),
        itemCount: count,
        itemBuilder: builder,
      ),
    );
  }
}

/// A large cover with its title and author, and a button to save it.
class _BookCell extends StatelessWidget {
  const _BookCell({super.key, required this.book, required this.heroTag, required this.onTap, required this.onSave});

  final BookItem book;
  final String heroTag;
  final VoidCallback onTap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.mdAll,
                        boxShadow: const [
                          BoxShadow(color: Color(0x55000000), blurRadius: 20, offset: Offset(0, 12), spreadRadius: -14),
                        ],
                      ),
                      child: AppCover(
                        title: book.title,
                        url: book.coverUrl,
                        width: constraints.maxWidth,
                        radius: AppRadius.md,
                        heroTag: heroTag,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(fontSize: 13, height: 1.4),
                  ),
                  if (book.authors.isNotEmpty)
                    Text(
                      book.authorLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(fontSize: 11, height: 1.4, color: AppColors.mutedForeground),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: _SaveButton(book: book, onTap: onSave),
          ),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.book, required this.onTap});

  final BookItem book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: book.isSaved ? 'Hapus dari simpanan'.tr : 'Simpan buku'.tr,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.card.withValues(alpha: 0.92),
        minimumSize: const Size.square(36),
        fixedSize: const Size.square(36),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(
        book.isSaved ? Iconsax.archive_tick : Iconsax.archive_add,
        size: 18,
        color: book.isSaved ? AppColors.primary : AppColors.foreground,
      ),
    );
  }
}

class _CellSkeleton extends StatelessWidget {
  const _CellSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          AppSkeleton(width: constraints.maxWidth, height: constraints.maxWidth * 1.5, radius: AppRadius.md),
          AppSkeleton(width: constraints.maxWidth * 0.8, height: 12),
        ],
      ),
    );
  }
}

/// The dark floating button that opens sorting and filters, with how many filters are on.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = 'Urutkan dan saring'.tr;

    return Semantics(
      button: true,
      label: count > 0 ? '$label, ${'@count saringan aktif'.trParams({'count': '$count'})}' : label,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.fullAll,
          boxShadow: const [
            BoxShadow(color: Color(0x80000000), blurRadius: 26, offset: Offset(0, 14), spreadRadius: -12),
          ],
        ),
        child: Material(
          color: AppColors.foreground,
          borderRadius: AppRadius.fullAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 8, count > 0 ? 14 : 20, 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const Icon(Iconsax.setting_4, size: 18, color: AppColors.onPrimary),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                    if (count > 0)
                      Container(
                        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: const Color(0xFFF2C14E), borderRadius: AppRadius.fullAll),
                        child: Text(
                          '$count',
                          textScaler: TextScaler.noScaling,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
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

class _SubTopics extends StatelessWidget {
  const _SubTopics({required this.controller});

  final BookListController controller;

  @override
  Widget build(BuildContext context) {
    final subTopics = controller.topic.value?.subTopics ?? const [];

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox(
        height: 64,
        child: Obx(
          () => ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 12),
            children: [
              for (final (id, name) in [
                (null, 'Semua'.tr),
                for (final subTopic in subTopics) (subTopic.id, subTopic.name),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppChip(
                    label: name,
                    isSelected: controller.subTopicId.value == id,
                    onTap: () => controller.showSubTopic(id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
