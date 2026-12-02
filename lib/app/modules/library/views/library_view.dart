import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/library_item.dart';
import '../../../data/repositories/library_repository.dart';
import '../controllers/library_controller.dart';
import 'widgets/library_lists.dart';
import 'widgets/library_notes.dart';
import 'widgets/list_forms.dart';

/// Saved, loved, started, and finished books.
class LibraryView extends GetView<LibraryController> {
  const LibraryView({super.key});

  static const _overscroll = 400.0;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical && notification.metrics.extentAfter < 400) {
              controller.loadMore();
            }

            return false;
          },
          child: AppRefresh(
            onRefresh: controller.reload,
            builder: (context, physics) => SingleChildScrollView(
              physics: physics,
              padding: EdgeInsets.only(bottom: padding.bottom + 24),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -_overscroll,
                    left: 0,
                    right: 0,
                    height: _overscroll + padding.top + 190,
                    child: const AppGreenBackdrop(),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: padding.top),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    'Koleksi'.tr,
                                    style: GoogleFonts.poppins(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.4,
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              Obx(
                                () => controller.section.value == LibrarySection.lists
                                    ? AppRoundButton(
                                        tooltip: 'Buat playlist'.tr,
                                        onTap: () => ListForms.createPlaylist(Get.find()),
                                        child: const Icon(Iconsax.add, size: 24, color: AppColors.onPrimary),
                                      )
                                    : AppRoundButton(
                                        tooltip: 'Cari buku'.tr,
                                        onTap: controller.openSearch,
                                        child: const Icon(
                                          Iconsax.search_normal_1,
                                          size: 20,
                                          color: AppColors.onPrimary,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        _Shelves(controller: controller),
                        Obx(
                          () => switch (controller.section.value) {
                            LibrarySection.books => AppPageCard(
                              padding: const EdgeInsets.all(16),
                              minHeight: 360,
                              child: _content(context),
                            ),
                            LibrarySection.lists => LibraryLists(controller: Get.find()),
                            LibrarySection.notes => LibraryNotes(controller: Get.find()),
                          },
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

  Widget _content(BuildContext context) {
    final page = controller.page;
    final error = controller.error.value;
    final shelf = controller.shelf.value;

    if (page == null && error != null) {
      return AppEmptyState(
        icon: Iconsax.wifi,
        title: 'Koleksi belum bisa dimuat'.tr,
        description: error,
        action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: controller.load),
      );
    }

    if (page == null) {
      return Semantics(
        label: 'Memuat koleksi'.tr,
        child: _Grid(children: [for (var tile = 0; tile < 6; tile++) const _TileSkeleton()]),
      );
    }

    if (page.items.isEmpty) {
      final (icon, title, description) = switch (shelf) {
        LibraryShelf.saved => (
          Iconsax.archive_add,
          'Belum ada buku disimpan'.tr,
          'Simpan buku yang ingin dibaca nanti.'.tr,
        ),
        LibraryShelf.liked => (Iconsax.heart, 'Belum ada buku disukai'.tr, 'Ketuk hati di buku yang kamu suka.'.tr),
        LibraryShelf.reading => (
          Iconsax.book_1,
          'Belum ada yang sedang dibaca'.tr,
          'Buku yang kamu mulai akan muncul di sini.'.tr,
        ),
        LibraryShelf.completed => (
          Iconsax.tick_circle,
          'Belum ada yang selesai'.tr,
          'Buku yang selesai dibaca akan muncul di sini.'.tr,
        ),
      };

      return AppEmptyState(icon: icon, title: title, description: description);
    }

    return Column(
      children: [
        _Grid(
          children: [
            for (final item in page.items) _Tile(item: item, shelf: shelf, onTap: () => controller.open(item)),
          ],
        ),
        if (controller.isLoadingMore.value)
          const Padding(
            padding: EdgeInsets.only(top: 20),
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
            ),
          ),
      ],
    );
  }
}

class _Shelves extends StatelessWidget {
  const _Shelves({required this.controller});

  final LibraryController controller;

  static const _labels = {
    LibraryShelf.saved: ('Disimpan', Iconsax.archive_add),
    LibraryShelf.liked: ('Disukai', Iconsax.heart),
    LibraryShelf.reading: ('Dibaca', Iconsax.book_1),
    LibraryShelf.completed: ('Selesai', Iconsax.tick_circle),
  };

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox(
        height: 74,
        child: Obx(() {
          final selected = controller.shelf.value;
          final section = controller.section.value;

          return ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            children: [
              for (final MapEntry(key: shelf, value: (label, icon)) in _labels.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppHeaderPill(
                    label: _withCount(label.tr, shelf),
                    icon: icon,
                    isSelected: section == LibrarySection.books && shelf == selected,
                    onTap: () => controller.show(shelf),
                  ),
                ),
              for (final (value, label, icon) in const [
                (LibrarySection.lists, 'Playlist', Iconsax.music_playlist),
                (LibrarySection.notes, 'Catatan', Iconsax.note_1),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppHeaderPill(
                    label: label.tr,
                    icon: icon,
                    isSelected: section == value,
                    onTap: () => controller.showSection(value),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  /// The number is only known once a shelf was opened.
  String _withCount(String label, LibraryShelf shelf) {
    final total = controller.pages[shelf]?.total ?? 0;

    return total > 0 ? '$label $total' : label;
  }
}

/// Three covers next to each other, more on wide screens.
class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  static const _gap = 14.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 130).floor().clamp(3, 6);
        final width = ((constraints.maxWidth - _gap * (columns - 1)) / columns).floorToDouble();

        return Align(
          alignment: Alignment.topLeft,
          child: Wrap(
            spacing: _gap,
            runSpacing: 18,
            children: [for (final child in children) SizedBox(width: width, child: child)],
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item, required this.shelf, required this.onTap});

  final LibraryItem item;
  final LibraryShelf shelf;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: [
        item.book.title,
        if (shelf == LibraryShelf.reading) '@percent persen'.trParams({'percent': '${item.percent}'}),
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AppCover(
                    title: item.book.title,
                    url: item.book.coverUrl,
                    width: constraints.maxWidth,
                    heroTag: 'library/${item.book.slug}',
                  ),
                  if (shelf == LibraryShelf.liked || shelf == LibraryShelf.completed)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.card.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: shelf == LibraryShelf.liked
                            ? const AppHeart(isFilled: true, size: 17)
                            : const Icon(Iconsax.tick_circle, size: 18, color: AppColors.primary),
                      ),
                    ),
                ],
              ),
              if (shelf == LibraryShelf.reading) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: AppRadius.fullAll,
                  child: LinearProgressIndicator(
                    value: item.percent / 100,
                    minHeight: 4,
                    color: AppColors.primary,
                    backgroundColor: AppColors.mutedSurface,
                  ),
                ),
              ],
              const SizedBox(height: 7),
              Text(
                item.book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(height: 1.35),
              ),
            ],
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
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          AppSkeleton(width: constraints.maxWidth, height: constraints.maxWidth * 1.5, radius: 10),
          AppSkeleton(width: constraints.maxWidth * 0.8, height: 12),
        ],
      ),
    );
  }
}
