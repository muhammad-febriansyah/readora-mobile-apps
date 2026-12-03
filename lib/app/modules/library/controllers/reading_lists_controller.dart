import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/home_data.dart';
import '../../../data/models/reading_list.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/reading_list_repository.dart';

/// The playlists and reading plans of the reader, also for their own pages.
class ReadingListsController extends GetxController {
  ReadingListsController(this._repository, this._language);

  final ReadingListRepository _repository;
  final LanguageService _language;
  late final Worker _languageWorker;

  /// Null until the first successful load.
  final playlists = Rxn<List<Playlist>>();
  final plans = Rxn<List<ReadingPlan>>();
  final error = RxnString();
  int _request = 0;

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(_language.current, (_) => load());
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    super.onClose();
  }

  Playlist? playlist(int id) => playlists.value?.where((playlist) => playlist.id == id).firstOrNull;

  ReadingPlan? plan(int id) => plans.value?.where((plan) => plan.id == id).firstOrNull;

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && playlists.value == null) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final message = await _fetch();

    if (message != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetch() async {
    final request = ++_request;

    try {
      final [loadedPlaylists as List<Playlist>, loadedPlans as List<ReadingPlan>] = await Future.wait<Object>([
        _repository.playlists(),
        _repository.plans(),
      ]);

      if (!isClosed && request == _request) {
        playlists.value = loadedPlaylists;
        plans.value = loadedPlans;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _request ? null : exception.message;
    }
  }

  /// Runs a change and loads the lists again. Null when it worked.
  Future<String?> _change(Future<void> Function() request) async {
    try {
      await request();
    } on ApiException catch (exception) {
      return exception.message;
    }

    await _fetch();

    return null;
  }

  Future<bool> _changeWithToast(Future<void> Function() request, {required String failed, String? done}) async {
    final message = await _change(request);

    if (message != null) {
      AppToast.error(failed, message: message);
    } else if (done != null) {
      AppToast.success(done);
    }

    return message == null;
  }

  Future<bool> createPlaylist(String name, {BookItem? book}) => _changeWithToast(
    () async {
      final playlist = await _repository.createPlaylist(name);

      if (book != null) {
        await _repository.setPlaylistBooks(playlist.id, [book]);
      }
    },
    failed: 'Playlist gagal dibuat'.tr,
    done: 'Playlist dibuat'.tr,
  );

  Future<bool> renamePlaylist(Playlist playlist, String name) =>
      _changeWithToast(() => _repository.renamePlaylist(playlist.id, name), failed: 'Playlist gagal diubah'.tr);

  Future<bool> deletePlaylist(Playlist playlist) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Hapus playlist?'.tr,
      message: 'Bukunya tetap ada, hanya playlist “@name” yang hilang.'.trParams({'name': playlist.name}),
      confirmLabel: 'Hapus playlist'.tr,
      isDestructive: true,
    );

    return isConfirmed &&
        await _changeWithToast(
          () => _repository.deletePlaylist(playlist.id),
          failed: 'Playlist gagal dihapus'.tr,
          done: 'Playlist dihapus'.tr,
        );
  }

  Future<bool> addToPlaylist(Playlist playlist, BookItem book) async {
    if (playlist.books.any((other) => other.slug == book.slug)) {
      AppToast.warning('Buku sudah ada di playlist ini'.tr);

      return false;
    }

    return _changeWithToast(
      () => _repository.setPlaylistBooks(playlist.id, [...playlist.books, book]),
      failed: 'Buku gagal ditambahkan'.tr,
      done: 'Ditambahkan ke @name'.trParams({'name': playlist.name}),
    );
  }

  Future<bool> removeFromPlaylist(Playlist playlist, BookItem book) => _changeWithToast(
    () => _repository.setPlaylistBooks(playlist.id, [...playlist.books.where((other) => other.slug != book.slug)]),
    failed: 'Buku gagal dikeluarkan'.tr,
  );

  /// The message of the server when it refuses.
  Future<String?> savePlan({
    int? id,
    required String title,
    required String? goal,
    required DateTime? targetDate,
    required List<BookItem> books,
  }) => _change(() => _repository.savePlan(id: id, title: title, goal: goal, targetDate: targetDate, books: books));

  /// Changes at once and goes back when the server refuses.
  Future<void> setCompleted(ReadingPlan plan, BookItem book, {required bool isCompleted}) async {
    final bookId = book.id;

    if (bookId == null) {
      return;
    }

    void show(bool value) => plans.value = [
      for (final other in plans.value ?? const <ReadingPlan>[])
        other.id != plan.id
            ? other
            : other.copyWith(
                books: [
                  for (final item in other.books)
                    item.book.slug == book.slug ? (book: item.book, isCompleted: value) : item,
                ],
              ),
    ];

    show(isCompleted);

    try {
      await _repository.setCompleted(plan.id, bookId, isCompleted: isCompleted);
    } on ApiException catch (exception) {
      show(!isCompleted);
      AppToast.error('Perubahan belum tersimpan'.tr, message: exception.message);
    }
  }

  Future<bool> deletePlan(ReadingPlan plan) async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Hapus rencana baca?'.tr,
      message: 'Bukunya tetap ada, hanya rencana “@name” yang hilang.'.trParams({'name': plan.title}),
      confirmLabel: 'Hapus rencana'.tr,
      isDestructive: true,
    );

    return isConfirmed &&
        await _changeWithToast(
          () => _repository.deletePlan(plan.id),
          failed: 'Rencana gagal dihapus'.tr,
          done: 'Rencana dihapus'.tr,
        );
  }
}
