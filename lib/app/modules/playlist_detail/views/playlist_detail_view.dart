import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/reading_list.dart';
import '../../../routes/app_links.dart';
import '../../assistant/views/widgets/pick_book_sheet.dart';
import '../../library/controllers/reading_lists_controller.dart';
import '../../library/views/widgets/list_forms.dart';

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

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final playlist = _lists.playlist(_id);
      final error = _lists.error.value;

      return AppGreenPage(
        greenHeight: 130,
        onRefresh: _lists.reload,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: AppPageBar(
            title: playlist?.name ?? 'Playlist'.tr,
            action: playlist == null
                ? null
                : AppRoundButton(
                    tooltip: 'Pilihan lain'.tr,
                    onTap: () => _openMenu(playlist),
                    child: const Icon(Iconsax.more, size: 20, color: AppColors.onPrimary),
                  ),
          ),
        ),
        bottomBar: playlist == null
            ? null
            : AppBottomBar(
                child: AppButton(
                  label: 'Tambah buku'.tr,
                  icon: Iconsax.add,
                  size: AppButtonSize.lg,
                  isExpanded: true,
                  onPressed: () => _addBook(playlist),
                ),
              ),
        children: [
          AppPageCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            minHeight: 280,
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
                      subtitle: '${index + 1}',
                      showsRating: false,
                      heroTag: 'playlist-$_id/${book.slug}',
                      isLast: index == playlist.books.length - 1,
                      onTap: () => Get.toNamed<void>(
                        AppLinks.bookDetail(book.slug),
                        arguments: BookOpening(book: book, heroTag: 'playlist-$_id/${book.slug}'),
                      ),
                      trailing: IconButton(
                        onPressed: () => _lists.removeFromPlaylist(playlist, book),
                        tooltip: 'Keluarkan @title'.trParams({'title': book.title}),
                        icon: const Icon(Iconsax.close_circle, size: 20, color: AppColors.mutedForeground),
                      ),
                    ),
                ],
              ),
              (_, final error?) => AppLoadError(message: error, onRetry: _lists.load),
              _ when _lists.playlists.value != null => AppEmptyState(
                icon: Iconsax.music_playlist,
                title: 'Playlist tidak ditemukan'.tr,
              ),
              _ => Column(children: [for (var row = 0; row < 4; row++) const AppBookTileSkeleton()]),
            },
          ),
        ],
      );
    });
  }
}
