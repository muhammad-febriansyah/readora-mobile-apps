import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/utils/simple_html.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

/// A page written in the admin panel, such as the privacy policy.
class StaticPageController extends GetxController {
  StaticPageController(this.slug, this._repository, this._language);

  final String slug;
  final AccountRepository _repository;
  final LanguageService _language;
  late final Worker _languageWorker;

  final title = RxnString();

  /// When the admin last changed the page, if the server says.
  final updatedAt = Rxn<DateTime>();
  final blocks = Rxn<List<HtmlBlock>>();
  final error = RxnString();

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

    try {
      final page = await _repository.page(slug);

      if (!isClosed) {
        title.value = page.title;
        updatedAt.value = page.updatedAt;
        blocks.value = SimpleHtml.parse(page.html);
      }
    } on ApiException catch (exception) {
      if (!isClosed && blocks.value == null) {
        error.value = exception.statusCode == 404 ? 'Halaman ini belum tersedia dalam bahasamu.'.tr : exception.message;
      }
    }
  }

  Future<bool> reload() async {
    await load();

    return error.value == null;
  }
}
