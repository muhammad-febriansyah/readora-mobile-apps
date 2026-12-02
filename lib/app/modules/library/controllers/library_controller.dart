import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/library_item.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/library_repository.dart';
import '../../../routes/app_links.dart';
import '../../search/views/book_search_sheet.dart';
import 'annotations_controller.dart';
import 'reading_lists_controller.dart';

/// What the collection shows: books, playlists and plans, or notes.
enum LibrarySection { books, lists, notes }

class LibraryController extends GetxController {
  LibraryController(this._repository, this._language);

  final LibraryRepository _repository;
  final LanguageService _language;
  late final Worker _languageWorker;

  final section = LibrarySection.books.obs;
  final shelf = LibraryShelf.saved.obs;

  /// Null until the shelf was loaded once.
  final pages = <LibraryShelf, LibraryPage>{}.obs;
  final error = RxnString();
  final isLoadingMore = false.obs;

  int _lastRequest = 0;

  LibraryPage? get page => pages[shelf.value];

  @override
  void onInit() {
    super.onInit();
    _languageWorker = ever(_language.current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    super.onClose();
  }

  /// Loads what the shown section needs, for example after another tab.
  Future<void> refreshShown() => switch (section.value) {
    LibrarySection.books => load(),
    LibrarySection.lists => Get.find<ReadingListsController>().load(),
    LibrarySection.notes => Get.find<AnnotationsController>().load(),
  };

  void showSection(LibrarySection value) {
    section.value = value;
    refreshShown();
  }

  void show(LibraryShelf value) {
    section.value = LibrarySection.books;
    shelf.value = value;
    isLoadingMore.value = false;
    // Other pages may have changed the shelf, so what is known shows meanwhile.
    load();
  }

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && page == null) {
      error.value = message;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() => switch (section.value) {
    LibrarySection.books => _reloadBooks(),
    LibrarySection.lists => Get.find<ReadingListsController>().reload(),
    LibrarySection.notes => Get.find<AnnotationsController>().reload(),
  };

  Future<bool> _reloadBooks() async {
    final message = await _fetch();

    if (message != null) {
      AppToast.error('Koleksi gagal dimuat ulang'.tr, message: message);
    } else {
      error.value = null;
    }

    return message == null;
  }

  Future<String?> _fetch() async {
    final request = ++_lastRequest;
    // A page that was still loading is dropped, so its spinner must go too.
    isLoadingMore.value = false;
    final target = shelf.value;

    try {
      final loaded = await _repository.load(target);

      if (!isClosed && request == _lastRequest) {
        pages[target] = loaded;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _lastRequest ? null : exception.message;
    }
  }

  Future<void> loadMore() async {
    if (section.value == LibrarySection.notes) {
      await Get.find<AnnotationsController>().loadMore();
    }

    final current = section.value == LibrarySection.books ? page : null;

    if (current == null || !current.hasMore || isLoadingMore.value) {
      return;
    }

    final request = ++_lastRequest;
    final target = shelf.value;
    isLoadingMore.value = true;

    try {
      final next = await _repository.load(target, page: current.page + 1);

      if (!isClosed && request == _lastRequest) {
        final known = {for (final item in current.items) item.book.slug};
        pages[target] = LibraryPage(
          items: [...current.items, ...next.items.where((item) => !known.contains(item.book.slug))],
          page: next.page,
          lastPage: next.lastPage,
          total: next.total,
        );
      }
    } on ApiException catch (exception) {
      if (!isClosed && request == _lastRequest) {
        // Scrolling again would repeat the request at once.
        pages[target] = LibraryPage(
          items: current.items,
          page: current.page,
          lastPage: current.page,
          total: current.total,
        );
        AppToast.error('Koleksi gagal dimuat'.tr, message: exception.message);
      }
    } finally {
      if (!isClosed && request == _lastRequest) {
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> open(LibraryItem item) async {
    await Get.toNamed<void>(
      AppLinks.bookDetail(item.book.slug),
      arguments: BookOpening(book: item.book, heroTag: 'library/${item.book.slug}'),
    );
    await _fetch();
  }

  void openSearch() => BookSearchSheet.show();
}
