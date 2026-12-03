import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_config.dart';

import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/simple_html.dart';
import '../../../data/models/blog.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/blog_repository.dart';

class BlogDetailController extends GetxController {
  BlogDetailController(this.slug, this._repository, this._language, {BlogPost? preview}) : post = Rxn(preview);

  final String slug;
  final BlogRepository _repository;
  final LanguageService _language;
  late final Worker _languageWorker;

  /// From the list at first, so the title shows while the text loads.
  final Rxn<BlogPost> post;
  final blocks = Rxn<List<HtmlBlock>>();
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    // The text on screen is in the old language, so it gives way to the new answer or its error.
    _languageWorker = ever(_language.current, (_) => load(replacesText: true));
    load();
  }

  @override
  void onClose() {
    _languageWorker.dispose();
    super.onClose();
  }

  int _request = 0;

  /// Keeps what is on screen when it fails, unless [replacesText].
  Future<String?> load({bool replacesText = false}) async {
    final request = ++_request;
    error.value = null;

    try {
      final article = await _repository.article(slug);

      if (!isClosed && request == _request) {
        post.value = article.post;
        blocks.value = SimpleHtml.parse(article.html);
      }

      return null;
    } on ApiException catch (exception) {
      final message = exception.statusCode == 404 ? 'Artikel ini belum tersedia dalam bahasamu.'.tr : exception.message;

      if (!isClosed && request == _request && (blocks.value == null || replacesText)) {
        blocks.value = null;
        error.value = message;
      }

      return message;
    }
  }

  /// Shares the title and the article's page on the website.
  Future<void> share() async {
    final link = Get.find<AppConfig>().webUrl('/blog/${Uri.encodeComponent(slug)}');
    final title = post.value?.title;
    final text = title == null ? link : '$title\n$link';

    try {
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: Rect.fromLTWH(Get.width / 2, Get.height / 2, 1, 1)),
      );
    } on PlatformException catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      AppToast.success('Tautan disalin'.tr);
    }
  }

  /// Pull to refresh. Says so when it fails.
  Future<void> reload() async {
    final message = await load();

    if (message != null && blocks.value != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    }
  }
}
