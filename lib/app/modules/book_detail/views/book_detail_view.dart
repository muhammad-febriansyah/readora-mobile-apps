import 'dart:ui';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/cover_tint.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_detail.dart';
import '../controllers/book_detail_controller.dart';
import '../../library/views/widgets/list_forms.dart';
import 'widgets/detail_bottom_bar.dart';
import 'widgets/detail_comments_tab.dart';
import 'widgets/detail_info.dart';
import 'widgets/detail_summary_tab.dart';
import 'widgets/note_sheet.dart';

/// A white sheet over the blurred cover. The cover itself stands on the edge of
/// the sheet, and the top bar turns white once the sheet scrolls under it.
class BookDetailView extends StatefulWidget {
  const BookDetailView({super.key});

  @override
  State<BookDetailView> createState() => _BookDetailViewState();
}

class _BookDetailViewState extends State<BookDetailView> {
  static const _barHeight = 60.0;

  /// How much of the cover stands on the sheet.
  static const _overlap = 84.0;

  late final BookDetailController _controller;
  final _scroll = ScrollController();

  /// From 0 over the cover to 1 once the sheet has reached the top bar.
  final _collapse = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    // The parameter belongs to the newest route later on.
    _controller = Get.find<BookDetailController>(tag: Get.parameters['slug'] ?? '');
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _collapse.dispose();
    super.dispose();
  }

  double get _coverWidth => (MediaQuery.sizeOf(context).width * 0.47).clamp(140.0, 220.0);

  void _onScroll() {
    final end = _coverWidth * 1.5 - _overlap;
    _collapse.value = ((_scroll.offset - end + 80) / 80).clamp(0.0, 1.0);

    if (_scroll.position.extentAfter < 400) {
      _controller.loadMoreComments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _collapse,
      builder: (context, collapse, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: collapse < 0.5 ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: child!,
      ),
      child: Scaffold(
        backgroundColor: AppColors.card,
        body: Obx(() {
          final detail = _controller.detail.value;
          final error = _controller.loadError.value;

          if (error != null && detail == null) {
            return _LoadError(message: error, onRetry: _controller.load);
          }

          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // Ends above the fold, so a bounce at the end of the page shows white.
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: MediaQuery.sizeOf(context).height * 0.7,
                      child: _Backdrop(url: _controller.book?.coverUrl, color: detail?.color ?? AppColors.primary),
                    ),
                    AppRefresh(onRefresh: _controller.reload, builder: (context, physics) => _page(physics, detail)),
                    Positioned(top: 0, left: 0, right: 0, child: _bar()),
                  ],
                ),
              ),
              if (detail != null) DetailBottomBar(controller: _controller, detail: detail),
            ],
          );
        }),
      ),
    );
  }

  Widget _page(ScrollPhysics physics, BookDetail? detail) {
    final media = MediaQuery.of(context);
    final top = media.padding.top + _barHeight;
    final coverWidth = _coverWidth;
    final coverHeight = coverWidth * 1.5;
    final sheetTop = top + coverHeight - _overlap;
    final book = _controller.book;

    return SingleChildScrollView(
      controller: _scroll,
      physics: physics,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(top: sheetTop),
            child: Container(
              width: double.infinity,
              // Short tabs still cover the backdrop and keep their place.
              constraints: BoxConstraints(minHeight: media.size.height),
              padding: const EdgeInsets.only(top: _overlap + 20, bottom: 24),
              decoration: const BoxDecoration(color: AppColors.card, borderRadius: AppRadius.xlTop),
              child: detail == null
                  ? DetailSkeleton(book: book)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DetailInfo(controller: _controller, detail: detail),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Obx(
                            () => AppTabs(
                              labels: [
                                'Ringkasan'.tr,
                                'Penulis'.tr,
                                _controller.commentsTotal.value > 0
                                    ? '${'Komentar'.tr} ${_controller.commentsTotal.value}'
                                    : 'Komentar'.tr,
                              ],
                              selectedIndex: _controller.tab.value.index,
                              onChanged: (index) => _controller.showTab(BookTab.values[index]),
                            ),
                          ),
                        ),
                        Obx(
                          () => switch (_controller.tab.value) {
                            BookTab.summary => DetailSummaryTab(controller: _controller, detail: detail),
                            BookTab.author => DetailAuthorTab(controller: _controller, detail: detail),
                            BookTab.comments => DetailCommentsTab(controller: _controller),
                          },
                        ),
                      ],
                    ),
            ),
          ),
          Positioned(
            top: top,
            left: 0,
            right: 0,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.mdAll,
                  boxShadow: const [
                    BoxShadow(color: Color(0x80000000), offset: Offset(0, 22), blurRadius: 36, spreadRadius: -12),
                  ],
                ),
                child: AppCover(
                  title: book?.title ?? '',
                  url: book?.coverUrl,
                  width: coverWidth,
                  color: detail?.color ?? AppColors.primary,
                  radius: AppRadius.md,
                  heroTag: _controller.opening?.heroTag,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openMenu() async {
    final detail = _controller.detail.value;

    if (detail == null) {
      return;
    }

    final action = await AppSheet.show<VoidCallback>(
      title: detail.book.title,
      builder: (context) {
        AppMenuTile tile(IconData icon, String label, VoidCallback action) =>
            AppMenuTile(icon: icon, label: label, onTap: () => Navigator.of(context).pop(action));

        return Column(
          children: [
            tile(
              _controller.isLiked.value ? Iconsax.heart_slash : Iconsax.heart,
              _controller.isLiked.value ? 'Batal suka'.tr : 'Suka buku ini'.tr,
              _controller.toggleLiked,
            ),
            tile(
              _controller.isSaved.value ? Iconsax.archive_tick : Iconsax.archive_add,
              _controller.isSaved.value ? 'Hapus dari simpanan'.tr : 'Simpan buku'.tr,
              _controller.toggleSaved,
            ),
            tile(Iconsax.music_playlist, 'Tambah ke playlist'.tr, () => ListForms.addToPlaylist(detail.book)),
            tile(Iconsax.note_1, 'Tulis catatan'.tr, () => NoteSheet.show(detail.book)),
            tile(Iconsax.magic_star, 'Diskusi dengan Libbi'.tr, _controller.openRoom),
            for (final author in detail.authors) tile(Iconsax.user, author.name, () => _controller.openAuthor(author)),
            tile(Iconsax.message, 'Tulis komentar'.tr, () {
              _controller.showTab(BookTab.comments);
              _controller.writeComment();
            }),
          ],
        );
      },
    );

    action?.call();
  }

  Widget _bar() {
    return ValueListenableBuilder(
      valueListenable: _collapse,
      builder: (context, collapse, _) {
        final icon = Color.lerp(AppColors.onPrimary, AppColors.foreground, collapse)!;
        final button = Color.lerp(const Color(0x40000000), AppColors.muted, collapse)!;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: collapse),
            border: Border(
              bottom: BorderSide(color: AppColors.border.withValues(alpha: collapse)),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: _barHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  spacing: 12,
                  children: [
                    AppRoundButton(
                      tooltip: 'Kembali'.tr,
                      background: button,
                      onTap: Get.back<void>,
                      child: Icon(Iconsax.arrow_left_2, size: 20, color: icon),
                    ),
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(
                          _controller.book?.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground.withValues(alpha: collapse),
                          ),
                        ),
                      ),
                    ),
                    AppRoundButton(
                      tooltip: 'Pilihan lain'.tr,
                      background: button,
                      onTap: _openMenu,
                      child: Icon(Iconsax.more, size: 20, color: icon),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The cover, blurred and darkened. Loaded very small, because the blur hides
/// every detail anyway.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.url, required this.color});

  final String? url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final source = Get.find<AppConfig>().mediaUrl(url);

    return RepaintBoundary(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: CoverTint.deep(color)),
            if (source != null)
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28, tileMode: TileMode.clamp),
                child: Image.network(
                  source,
                  fit: BoxFit.cover,
                  cacheWidth: 96,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            // White text and icons stay readable on a bright cover.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x8C000000), Color(0x4D000000)],
                  stops: [0, 0.5],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: AppRoundButton(
                  tooltip: 'Kembali'.tr,
                  background: AppColors.muted,
                  onTap: Get.back<void>,
                  child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.foreground),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: AppEmptyState(
                    icon: Iconsax.book_1,
                    title: 'Buku belum bisa dimuat'.tr,
                    description: message,
                    action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: onRetry),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
