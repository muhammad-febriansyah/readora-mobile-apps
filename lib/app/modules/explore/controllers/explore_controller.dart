import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/book_detail.dart';
import '../../../data/models/book_list_filter.dart';
import '../../../data/models/explore_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';
import '../../search/views/book_search_sheet.dart';
import '../views/widgets/authors_sheet.dart';
import '../views/widgets/topics_sheet.dart';

class ExploreController extends GetxController {
  ExploreController(this._repository, this._language);

  final CatalogRepository _repository;
  final LanguageService _language;
  late final Worker _languageWorker;

  /// Null until the first successful load.
  final data = Rxn<ExploreData>();
  final error = RxnString();
  int _request = 0;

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

  Future<void> load() async {
    error.value = null;
    final message = await _fetch();

    if (message != null && data.value == null) {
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
      final loaded = await _repository.explore();

      if (!isClosed && request == _request) {
        data.value = loaded;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _request ? null : exception.message;
    }
  }

  void openSearch() => BookSearchSheet.show(suggestions: data.value?.popular ?? const []);

  void openBook(BookOpening opening) => Get.toNamed<void>(AppLinks.bookDetail(opening.book.slug), arguments: opening);

  void openTopic(Topic topic) => openList(BookListFilter(title: topic.name, categoryId: topic.id));

  void openList(BookListFilter filter) => Get.toNamed<void>(Routes.BOOK_LIST, arguments: filter);

  void openAuthor(AuthorItem author) => Get.toNamed<void>(AppLinks.author(author.slug), arguments: author);

  Future<void> openTopics() async {
    final topic = await TopicsSheet.show(data.value?.topics ?? const []);

    if (topic != null) {
      openTopic(topic);
    }
  }

  Future<void> openAuthors() async {
    final author = await AuthorsSheet.show();

    if (author != null) {
      openAuthor(author);
    }
  }
}
