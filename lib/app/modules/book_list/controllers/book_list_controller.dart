import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/explore_data.dart';
import '../../../data/models/home_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../routes/app_links.dart';
import '../../search/views/book_search_sheet.dart';

/// What the filter sheet changes.
class BookListOptions {
  const BookListOptions({required this.sort, this.access, this.hasAudio = false});

  final String sort;
  final String? access;
  final bool hasAudio;

  @override
  bool operator ==(Object other) =>
      other is BookListOptions && other.sort == sort && other.access == access && other.hasAudio == hasAudio;

  @override
  int get hashCode => Object.hash(sort, access, hasAudio);
}

class BookListController extends PagedController<BookItem> {
  BookListController({required this.filter, required this._books, required this._catalog})
    : options = BookListOptions(sort: filter.sort ?? 'popular', access: filter.access, hasAudio: filter.hasAudio).obs;

  final BookListFilter filter;
  final BookRepository _books;
  final CatalogRepository _catalog;

  final Rx<BookListOptions> options;
  final topic = Rxn<Topic>();
  final subTopicId = RxnInt();

  /// Books whose save button is waiting for the server.
  final saving = <String>{}.obs;

  String get title => topic.value?.name ?? filter.title;

  @override
  Future<Paged<BookItem>> fetch(int page) {
    final shown = options.value;

    return _books.list(
      sort: shown.sort,
      page: page,
      categoryId: filter.categoryId,
      subCategoryId: subTopicId.value,
      access: shown.access,
      hasAudio: shown.hasAudio,
    );
  }

  @override
  Object keyOf(BookItem item) => item.slug;

  /// The topic has its sub topics and its name in the current language. The
  /// list works without them.
  @override
  Future<void> alsoLoad() async {
    if (filter.categoryId == null) {
      return;
    }

    try {
      final topics = await _catalog.topics();

      if (!isClosed) {
        topic.value = topics.where((topic) => topic.id == filter.categoryId).firstOrNull;
      }
    } on ApiException catch (_) {
      return;
    }
  }

  void showSubTopic(int? id) {
    if (subTopicId.value != id) {
      subTopicId.value = id;
      load(isNew: true);
    }
  }

  void apply(BookListOptions value) {
    if (options.value != value) {
      options.value = value;
      load(isNew: true);
    }
  }

  void openSearch() => BookSearchSheet.show();

  Future<void> open(BookItem book) async {
    await Get.toNamed<void>(
      AppLinks.bookDetail(book.slug),
      arguments: BookOpening(book: book, heroTag: heroTag(book)),
    );
  }

  String heroTag(BookItem book) => 'list-$hashCode/${book.slug}';

  /// Changes at once and goes back when the server refuses.
  Future<void> toggleSaved(BookItem book) async {
    if (!saving.add(book.slug)) {
      return;
    }

    replace(_withSaved(book, !book.isSaved));

    try {
      await _books.setSaved(book.slug, isSaved: !book.isSaved);
    } on ApiException catch (exception) {
      if (!isClosed) {
        replace(book);
        AppToast.error('Gagal mengubah simpanan'.tr, message: exception.message);
      }
    } finally {
      saving.remove(book.slug);
    }
  }

  BookItem _withSaved(BookItem book, bool isSaved) => BookItem(
    slug: book.slug,
    title: book.title,
    id: book.id,
    coverUrl: book.coverUrl,
    categoryName: book.categoryName,
    authors: book.authors,
    rating: book.rating,
    ratingCount: book.ratingCount,
    isSaved: isSaved,
  );
}
