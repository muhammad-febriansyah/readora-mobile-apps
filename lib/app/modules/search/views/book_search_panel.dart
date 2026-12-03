import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/number_text.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/home_data.dart';
import '../controllers/search_controller.dart';

const _gutter = 16.0;
const _line = BorderSide(color: AppColors.mutedSurface);

/// The search field with recent searches, suggestions, and results below it.
class BookSearchPanel extends StatefulWidget {
  const BookSearchPanel({
    super.key,
    required this.controller,
    required this.onOpen,
    this.suggestions = const [],
    this.onCancel,
  });

  final SearchController controller;
  final ValueChanged<BookItem> onOpen;

  /// Shown before anything is typed.
  final List<BookItem> suggestions;

  /// Adds the cancel button next to the field.
  final VoidCallback? onCancel;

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
    final onCancel = widget.onCancel;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(_gutter, 0, onCancel == null ? _gutter : 4, 8),
          child: Row(
            children: [
              Expanded(child: _field()),
              if (onCancel != null)
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(48, 48),
                    textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  child: Text('Batal'.tr),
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

  Widget _field() {
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        AppTextField(
          controller: _controller.text,
          focusNode: _controller.focus,
          hint: 'Judul atau penulis'.tr,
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
    );
  }

  List<Widget> _idle() {
    final recent = _controller.recent;

    return [
      if (recent.isNotEmpty) ...[
        _Heading(
          title: 'Pencarian terakhir'.tr,
          action: TextButton(
            onPressed: _controller.forgetAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(48, 44),
              textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
            ),
            child: Text('Hapus semua'.tr),
          ),
        ),
        for (final (index, term) in recent.indexed)
          _RecentTile(
            key: ValueKey(term),
            term: term,
            isFirst: index == 0,
            onTap: () => _controller.useRecent(term),
            onRemove: () => _controller.forget(term),
          ),
      ],
      if (widget.suggestions.isNotEmpty) ...[
        if (recent.isNotEmpty) const SizedBox(height: 12),
        _Heading(title: 'Untuk kamu'.tr),
        for (final (index, book) in widget.suggestions.indexed)
          _BookTile(book: book, isFirst: index == 0, onTap: () => _open(book)),
      ],
    ];
  }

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
      for (final (index, book) in _controller.books.indexed)
        _BookTile(book: book, isFirst: index == 0, onTap: () => _open(book)),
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
      padding: const EdgeInsets.fromLTRB(_gutter, 10, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.foreground),
              ),
            ),
          ),
          if (action case final button?) button else const SizedBox(height: 44),
        ],
      ),
    );
  }
}

/// A recent search: tap to search again, or remove it from the list.
class _RecentTile extends StatelessWidget {
  const _RecentTile({
    super.key,
    required this.term,
    required this.isFirst,
    required this.onTap,
    required this.onRemove,
  });

  final String term;
  final bool isFirst;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter),
      child: DecoratedBox(
        decoration: BoxDecoration(border: isFirst ? null : const Border(top: _line)),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      spacing: 12,
                      children: [
                        const Icon(Iconsax.clock, size: 19, color: AppColors.mutedForeground),
                        Expanded(
                          child: Text(
                            term,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onRemove,
              tooltip: 'Hapus @term dari pencarian terakhir'.trParams({'term': term}),
              iconSize: 18,
              color: AppColors.mutedForeground,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

/// A book with its author and rating.
class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.isFirst, required this.onTap});

  final BookItem book;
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _gutter),
            child: DecoratedBox(
              decoration: BoxDecoration(border: isFirst ? null : const Border(top: _line)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  spacing: 12,
                  children: [
                    ExcludeSemantics(
                      child: AppCover(title: book.title, url: book.coverUrl, width: 46, radius: 6),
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
      ),
    );
  }
}

class _TileSkeleton extends StatelessWidget {
  const _TileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: _gutter, vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          AppSkeleton(width: 46, height: 69, radius: 6),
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
