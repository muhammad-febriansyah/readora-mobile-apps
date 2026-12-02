import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/home_data.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../controllers/book_list_controller.dart';
import 'widgets/book_filter_sheet.dart';

/// Books of a topic, or of a row on another page.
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

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final subTopics = _controller.topic.value?.subTopics ?? const [];

      return AppGreenPage(
        greenHeight: subTopics.isEmpty ? 170 : 220,
        onRefresh: _controller.reload,
        onEnd: _controller.loadMore,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageBar(
              title: _controller.title,
              action: AppRoundButton(
                tooltip: 'Cari buku'.tr,
                onTap: _controller.openSearch,
                child: const Icon(Iconsax.search_normal_1, size: 20, color: AppColors.onPrimary),
              ),
            ),
            if (subTopics.isNotEmpty) _SubTopics(controller: _controller),
            _SortLine(controller: _controller, onTap: _openFilter),
          ],
        ),
        children: [
          AppPageCard(padding: const EdgeInsets.symmetric(vertical: 6), minHeight: 320, child: _content(context)),
        ],
      );
    });
  }

  Widget _content(BuildContext context) {
    final list = _controller.list.value;
    final error = _controller.error.value;

    if (list == null && error != null) {
      return AppLoadError(message: error, onRetry: _controller.load);
    }

    if (list == null) {
      return Semantics(
        label: 'Memuat buku'.tr,
        child: Column(children: [for (var row = 0; row < 6; row++) const AppBookTileSkeleton()]),
      );
    }

    if (list.items.isEmpty) {
      return AppEmptyState(
        icon: Iconsax.book_1,
        title: 'Tidak ada buku yang cocok'.tr,
        description: 'Coba topik atau saringan lain.'.tr,
        action: AppButton(
          label: 'Ubah saringan'.tr,
          icon: Iconsax.filter,
          variant: AppButtonVariant.outline,
          onPressed: _openFilter,
        ),
      );
    }

    return Column(
      children: [
        for (final (index, book) in list.items.indexed)
          AppBookTile(
            key: ValueKey(book.slug),
            book: book,
            heroTag: _controller.heroTag(book),
            isLast: index == list.items.length - 1,
            onTap: () => _controller.open(book),
            trailing: _SaveButton(book: book, onTap: () => _controller.toggleSaved(book)),
          ),
        if (_controller.isLoadingMore.value) const AppLoadingMore(),
      ],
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
      icon: Icon(
        book.isSaved ? Iconsax.archive_tick : Iconsax.archive_add,
        size: 21,
        color: book.isSaved ? AppColors.primary : AppColors.mutedForeground,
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
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            children: [
              for (final (id, name) in [
                (null, 'Semua'.tr),
                for (final subTopic in subTopics) (subTopic.id, subTopic.name),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppHeaderPill(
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

/// How many books there are and how they are sorted.
class _SortLine extends StatelessWidget {
  const _SortLine({required this.controller, required this.onTap});

  final BookListController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = controller.list.value?.total;
    final options = controller.options.value;
    final style = GoogleFonts.poppins(fontSize: 13, color: AppColors.onPrimary);
    final filters = [if (options.access != null) 1, if (options.hasAudio) 1].length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 12, 8),
      child: Row(
        children: [
          Expanded(child: Text(total == null ? '' : '@count buku'.trParams({'count': '$total'}), style: style)),
          Semantics(
            button: true,
            label: 'Urutkan dan saring'.tr,
            excludeSemantics: true,
            onTap: onTap,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(99),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Row(
                  spacing: 6,
                  children: [
                    const Icon(Iconsax.sort, size: 18, color: AppColors.onPrimary),
                    Text(
                      [BookFilterSheet.sortLabel(options.sort), if (filters > 0) '+$filters'].join(' '),
                      style: GoogleFonts.poppins(textStyle: style, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
