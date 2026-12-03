import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_cover_flow.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/home_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/home_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';
import '../../search/views/book_search_sheet.dart';

class HomeController extends GetxController {
  HomeController(this._repository, this._language, this.auth);

  final HomeRepository _repository;
  final LanguageService _language;
  final AuthService auth;
  late final Worker _languageWorker;

  final pageController = PageController(viewportFraction: AppCoverFlow.viewportFraction);

  /// Null until the first successful load.
  final home = Rxn<HomeData>();

  /// The book in the middle of the carousel.
  final activeIndex = 0.obs;

  /// Null unless the page could not be loaded and there is nothing to show.
  final loadError = RxnString();

  int _lastRequest = 0;

  FeaturedBook? get activeBook => home.value?.featured.elementAtOrNull(activeIndex.value);

  @override
  void onInit() {
    super.onInit();
    // Titles, categories, and banners come in the language of the request.
    _languageWorker = ever(_language.current, (_) => load());
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    pageController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    loadError.value = null;

    final error = await _fetch();

    if (error != null && home.value == null) {
      loadError.value = error;
    }
  }

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final error = await _fetch();

    if (error != null) {
      AppToast.error('Beranda gagal dimuat ulang'.tr, message: error);
    }

    return error == null;
  }

  /// Returns the message of a failure that is still relevant.
  Future<String?> _fetch() async {
    final request = ++_lastRequest;

    try {
      final data = await _repository.load();

      // A newer request answers with newer data.
      if (!isClosed && request == _lastRequest) {
        _show(data);
      }

      return null;
    } on ApiException catch (error) {
      return isClosed || request != _lastRequest ? null : error.message;
    }
  }

  /// The carousel stays on the same book when it is still there. Otherwise it
  /// starts in the middle, so covers peek out on both sides.
  void _show(HomeData data) {
    final activeSlug = activeBook?.book.slug;
    final index = data.featured.indexWhere((item) => item.book.slug == activeSlug);

    activeIndex.value = index < 0 ? (data.featured.length - 1) ~/ 2 : index;
    home.value = data;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isClosed && pageController.positions.length == 1) {
        pageController.jumpToPage(activeIndex.value);
      }
    });
  }

  void openSearch() => BookSearchSheet.show(suggestions: [...?home.value?.featured.map((item) => item.book)]);

  Future<void> openNotifications() async {
    await Get.toNamed<void>(Routes.NOTIFICATIONS);
    await _fetch();
  }

  static String featuredTag(BookItem book) => 'featured/${book.slug}';

  Future<void> open(BookOpening opening) async {
    await Get.toNamed<void>(AppLinks.bookDetail(opening.book.slug), arguments: opening);
    // The reader may have read on or subscribed.
    await _fetch();
  }

  void openBook(BookItem book) => open(BookOpening(book: book));

  void openFeatured(BookItem book) => open(BookOpening(book: book, heroTag: featuredTag(book)));

  Future<void> read(FeaturedBook item) async {
    final summary = item.reading;

    if (summary != null) {
      await _openReader(item.book, summary.id);
    }
  }

  Future<void> resume(ContinueReading item) => _openReader(item.book, item.summaryId);

  Future<void> listen(FeaturedBook item) async {
    final summary = item.audio;

    if (summary == null) {
      AppToast.warning('Audio buku ini belum tersedia'.tr);
    } else if (!item.canReadFull) {
      AppToast.warning('Audio khusus anggota'.tr, message: 'Berlangganan untuk mendengarkan buku ini.'.tr);
    } else {
      await Get.toNamed<void>(AppLinks.audioPlayer(slug: item.book.slug, summaryId: summary.id));
      await _fetch();
    }
  }

  void openRow(HomeRow row) => _openList(BookListFilter(title: row.categoryName, categoryId: row.categoryId));

  void openPopular() => _openList(BookListFilter(title: 'Sedang populer'.tr, sort: 'popular'));

  void openNewest() => _openList(BookListFilter(title: 'Baru ditambahkan'.tr, sort: 'newest'));

  void _openList(BookListFilter filter) => Get.toNamed<void>(Routes.BOOK_LIST, arguments: filter);

  void openStreak() => Get.toNamed<void>(Routes.STREAK);

  Future<void> openPlans() async {
    await Get.toNamed<void>(Routes.PLANS);
    await _fetch();
  }

  /// The interests page refreshes home after a save.
  void openInterests() => Get.toNamed<void>(Routes.INTERESTS);

  Future<void> _openReader(BookItem book, int summaryId) async {
    await Get.toNamed<void>(AppLinks.reader(slug: book.slug, summaryId: summaryId));
    await _fetch();
  }
}
