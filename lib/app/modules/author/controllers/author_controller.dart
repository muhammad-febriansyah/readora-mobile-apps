import 'package:get/get.dart';

import '../../../core/utils/paged_controller.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/explore_data.dart';
import '../../../data/models/home_data.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../routes/app_links.dart';

/// An author and their books, the list of which can grow.
class AuthorController extends PagedController<BookItem> {
  AuthorController({required this.slug, required this._books, required this._catalog, AuthorItem? opening})
    : author = Rxn(opening);

  final String slug;
  final BookRepository _books;
  final CatalogRepository _catalog;

  /// Known at once when the page was opened from a list.
  final Rxn<AuthorItem> author;
  final showsWholeBio = false.obs;

  @override
  Future<Paged<BookItem>> fetch(int page) => _books.list(sort: 'popular', author: slug, page: page);

  @override
  Object keyOf(BookItem item) => item.slug;

  @override
  Future<void> alsoLoad() async {
    final loaded = await _catalog.author(slug);

    if (!isClosed) {
      author.value = loaded;
    }
  }

  String heroTag(BookItem book) => 'author-$hashCode/${book.slug}';

  void open(BookItem book) => Get.toNamed<void>(
    AppLinks.bookDetail(book.slug),
    arguments: BookOpening(book: book, heroTag: heroTag(book)),
  );
}
