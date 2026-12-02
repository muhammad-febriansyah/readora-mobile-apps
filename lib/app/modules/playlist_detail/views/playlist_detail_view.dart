import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/reading_list.dart';
import '../../../routes/app_links.dart';
import '../../assistant/views/widgets/pick_book_sheet.dart';
import '../../library/controllers/reading_lists_controller.dart';
import '../../library/views/widgets/list_forms.dart';
import 'widgets/playlist_collage.dart';

/// The books of a playlist. The list itself lives in the collection.
class PlaylistDetailView extends StatefulWidget {
  const PlaylistDetailView({super.key});

  @override
  State<PlaylistDetailView> createState() => _PlaylistDetailViewState();
}

class _PlaylistDetailViewState extends State<PlaylistDetailView> {
  final _lists = Get.find<ReadingListsController>();
  late final int _id;

  @override
  void initState() {
    super.initState();
    _id = int.tryParse(Get.parameters['id'] ?? '') ?? 0;

    if (_lists.playlists.value == null) {
      _lists.load();
    }
  }

  Future<void> _addBook(Playlist playlist) async {
    final book = await PickBookSheet.show(title: 'Tambah buku'.tr, action: 'Tambah'.tr);

    if (book != null) {
      await _lists.addToPlaylist(playlist, book);
    }
  }

  Future<void> _openMenu(Playlist playlist) async {
    final action = await AppSheet.show<String>(
      title: playlist.name,
      builder: (context) => Column(
        children: [
          AppMenuTile(
            icon: Iconsax.edit_2,
            label: 'Ubah nama playlist'.tr,
            onTap: () => Navigator.of(context).pop('rename'),
          ),
          AppMenuTile(
            icon: Iconsax.trash,
            label: 'Hapus playlist'.tr,
            isDestructive: true,
            onTap: () => Navigator.of(context).pop('delete'),
          ),
        ],
      ),
    );

    if (action == 'rename') {
      await ListForms.renamePlaylist(_lists, playlist);
    } else if (action == 'delete' && await _lists.deletePlaylist(playlist) && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _openBook(BookItem book) {
    Get.toNamed<void>(
      AppLinks.bookDetail(book.slug),
      arguments: BookOpening(book: book, heroTag: 'playlist-$_id/${book.slug}'),
    );
  }

  Future<void> _openBookMenu(Playlist playlist, BookItem book) async {
    final action = await AppSheet.show<String>(
      title: book.title,
      builder: (context) => Column(
        children: [
          AppMenuTile(icon: Iconsax.book_1, label: 'Buka buku'.tr, onTap: () => Navigator.of(context).pop('open')),
          AppMenuTile(
            icon: Iconsax.trash,
            label: 'Keluarkan'.tr,
            isDestructive: true,
            onTap: () => Navigator.of(context).pop('remove'),
          ),
        ],
      ),
    );

    if (action == 'open') {
      _openBook(book);
    } else if (action == 'remove') {
      await _lists.removeFromPlaylist(playlist, book);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final playlist = _lists.playlist(_id);
      final error = _lists.error.value;

      return AppGreenPage(
        statusBar: SystemUiOverlayStyle.dark,
        greenHeight: 0,
        backdrop: const ColoredBox(color: AppColors.background),
        onRefresh: _lists.reload,
        header: AppPageBar(
          title: playlist == null ? 'Playlist'.tr : '',
          color: AppColors.foreground,
          buttonColor: AppColors.card,
          action: playlist == null
              ? null
              : AppRoundButton(
                  tooltip: 'Pilihan lain'.tr,
                  background: AppColors.card,
                  onTap: () => _openMenu(playlist),
                  child: const Icon(Iconsax.more, size: 20, color: AppColors.foreground),
                ),
        ),
        children: [
          if (playlist != null) _Heading(playlist: playlist, onAdd: () => _addBook(playlist)),
          AppPageCard(
            top: 14,
            padding: const EdgeInsets.symmetric(vertical: 4),
            minHeight: playlist == null || playlist.books.isEmpty ? 280 : 0,
            child: switch ((playlist, error)) {
              (final playlist?, _) when playlist.books.isEmpty => AppEmptyState(
                icon: Iconsax.book_1,
                title: 'Playlist masih kosong'.tr,
                description: 'Tambahkan buku yang ingin dibaca.'.tr,
              ),
              (final playlist?, _) => Column(
                children: [
                  for (final (index, book) in playlist.books.indexed)
                    AppBookTile(
                      key: ValueKey(book.slug),
                      book: book,
                      coverWidth: 42,
                      showsRating: false,
                      heroTag: 'playlist-$_id/${book.slug}',
                      isLast: index == playlist.books.length - 1,
                      onTap: () => _openBook(book),
                      trailing: IconButton(
                        onPressed: () => _openBookMenu(playlist, book),
                        tooltip: 'Pilihan lain'.tr,
                        icon: const Icon(Iconsax.more, size: 20, color: AppColors.mutedForeground),
                      ),
                    ),
                ],
              ),
              (_, final error?) => AppLoadError(message: error, onRetry: _lists.load),
              _ when _lists.playlists.value != null => AppEmptyState(
                icon: Iconsax.music_playlist,
                title: 'Playlist tidak ditemukan'.tr,
              ),
              _ => Column(children: [for (var row = 0; row < 4; row++) const AppBookTileSkeleton(coverWidth: 42)]),
            },
          ),
        ],
      );
    });
  }
}

/// The collage, the name, and the two actions above the books.
class _Heading extends StatelessWidget {
  const _Heading({required this.playlist, required this.onAdd});

  final Playlist playlist;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.mutedForeground);
    final lists = Get.find<ReadingListsController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 16,
            children: [
              PlaylistCollage(books: playlist.books),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Playlist'.tr, style: muted),
                    Semantics(
                      header: true,
                      child: Text(
                        playlist.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('@count buku'.trParams({'count': '${playlist.books.length}'}), style: muted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: AppButton(label: 'Tambah buku'.tr, icon: Iconsax.add, isExpanded: true, onPressed: onAdd),
              ),
              DecoratedBox(
                decoration: const ShapeDecoration(
                  shape: CircleBorder(side: BorderSide(color: AppColors.border, width: 1.5)),
                ),
                child: AppRoundButton(
                  tooltip: 'Ubah nama playlist'.tr,
                  background: AppColors.card,
                  onTap: () => ListForms.renamePlaylist(lists, playlist),
                  child: const Icon(Iconsax.edit_2, size: 18, color: AppColors.foreground),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
