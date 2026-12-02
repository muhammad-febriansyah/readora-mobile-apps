import 'package:get/get.dart' show Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/home_data.dart';
import '../controllers/search_controller.dart';

const _gutter = 16.0;

/// The search field with recent searches, suggestions, and results below it.
class BookSearchPanel extends StatefulWidget {
  const BookSearchPanel({super.key, required this.controller, required this.onOpen, this.suggestions = const []});

  final SearchController controller;
  final ValueChanged<BookItem> onOpen;

  /// Shown before anything is typed.
  final List<BookItem> suggestions;

  @override
  State<BookSearchPanel> createState() => _BookSearchPanelState();
}

class _BookSearchPanelState extends State<BookSearchPanel> {
  SearchController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.focus.requestFocus();
      }
    });
  }

  void _open(BookItem book) {
    _controller.recordOpen();
    widget.onOpen(book);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical && notification.metrics.extentAfter < 400) {
      _controller.loadMore();
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 8),
          child: Stack(
            alignment: AlignmentDirectional.centerEnd,
            children: [
              AppTextField(
                controller: _controller.text,
                focusNode: _controller.focus,
                hint: 'Judul atau penulis'.tr,
                isFilled: true,
                prefixIcon: Iconsax.search_normal,
                textInputAction: TextInputAction.search,
                onChanged: _controller.onTyping,
                onSubmitted: _controller.submit,
              ),
              ValueListenableBuilder(
                valueListenable: _controller.text,
                builder: (_, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        onPressed: _controller.clear,
                        tooltip: 'Hapus pencarian'.tr,
                        iconSize: 18,
                        color: AppColors.mutedForeground,
                        icon: const Icon(Iconsax.close_circle),
                      ),
              ),
            ],
          ),
        ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: Obx(
              () => ListView(
                // Starts at the top again for every new search.
                key: ValueKey(_controller.query.value),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom + 24,
                ),
                children: _controller.query.value.isEmpty ? _idle() : _results(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _idle() => [
    if (_controller.recent.isNotEmpty) ...[
      _Heading(
        title: 'Pencarian terakhir'.tr,
        action: TextButton(onPressed: _controller.forgetAll, child: Text('Hapus semua'.tr)),
      ),
      for (final term in _controller.recent) _RecentTile(term: term, onTap: () => _controller.useRecent(term)),
    ],
    if (widget.suggestions.isNotEmpty) ...[
      _Heading(title: 'Untuk kamu'.tr),
      for (final book in widget.suggestions) _BookTile(book: book, onTap: () => _open(book)),
    ],
  ];

  List<Widget> _results() {
    final error = _controller.error.value;

    if (error != null) {
      return [
        AppEmptyState(
          icon: Iconsax.wifi,
          title: 'Pencarian gagal'.tr,
          description: error,
          action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: _controller.retry),
        ),
      ];
    }

    if (_controller.isLoading.value && _controller.books.isEmpty) {
      return [
        Semantics(
          label: 'Mencari buku'.tr,
          child: const Column(children: [_TileSkeleton(), _TileSkeleton(), _TileSkeleton(), _TileSkeleton()]),
        ),
      ];
    }

    if (_controller.books.isEmpty) {
      return [
        AppEmptyState(
          icon: Iconsax.search_status,
          title: 'Buku tidak ditemukan'.tr,
          description: 'Coba judul lain, nama penulis, atau kata yang lebih pendek.'.tr,
        ),
      ];
    }

    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(_gutter, 8, _gutter, 4),
        child: Semantics(
          liveRegion: true,
          child: Text(
            '@count buku ditemukan'.trParams({'count': '${_controller.total.value}'}),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground),
          ),
        ),
      ),
      for (final book in _controller.books) _BookTile(book: book, onTap: () => _open(book)),
      if (_controller.isLoadingMore.value) const _TileSkeleton(),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
          ),
          if (action case final button?) button else const SizedBox(height: 48),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.term, required this.onTap});

  final String term;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _gutter),
            child: Row(
              spacing: 14,
              children: [
                const Icon(Iconsax.clock, size: 18, color: AppColors.mutedForeground),
                Expanded(child: Text(term, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.onTap});

  final BookItem book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: 8),
            child: Row(
              spacing: 14,
              children: [
                ExcludeSemantics(
                  child: AppCover(title: book.title, url: book.coverUrl, width: 52, radius: AppRadius.sm),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                      if (book.authors.isNotEmpty)
                        Text(book.authorLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                      if (book.categoryName case final category?)
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: AppColors.primary),
                        ),
                    ],
                  ),
                ),
                const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TileSkeleton extends StatelessWidget {
  const _TileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: _gutter, vertical: 8),
      child: Row(
        spacing: 14,
        children: [
          AppSkeleton(width: 52, height: 78, radius: AppRadius.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [AppSkeleton(width: 180), AppSkeleton(width: 110, height: 12)],
            ),
          ),
        ],
      ),
    );
  }
}
