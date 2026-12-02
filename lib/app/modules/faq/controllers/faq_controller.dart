import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/site_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../core/utils/simple_html.dart';
import '../../../data/models/account.dart';
import '../../../data/repositories/account_repository.dart';

/// Frequently asked questions and how to reach Readora.
class FaqController extends PagedController<FaqItem> {
  FaqController(this._repository, this.site, this.language);

  final AccountRepository _repository;
  final SiteService site;
  final LanguageService language;

  final openId = RxnInt();

  /// The search field. Questions are filtered on the phone, as all of them are loaded at once.
  final searchText = TextEditingController();
  final query = ''.obs;

  /// The chosen category chip, or null for every category.
  final category = RxnString();

  @override
  void onClose() {
    searchText.dispose();
    super.onClose();
  }

  @override
  Future<Paged<FaqItem>> fetch(int page) async {
    final items = await _repository.faqs();

    return Paged(items: items, page: 1, lastPage: 1, total: items.length);
  }

  @override
  Object keyOf(FaqItem item) => item.id;

  /// The questions in the chosen category whose question or answer holds what the reader typed.
  List<FaqItem> matching(List<FaqItem> items) {
    final words = query.value.trim().toLowerCase();
    final chosen = category.value;

    return [
      for (final item in items)
        if ((chosen == null || item.category == chosen) &&
            (words.isEmpty ||
                item.question.toLowerCase().contains(words) ||
                SimpleHtml.toText(item.answer).toLowerCase().contains(words)))
          item,
    ];
  }

  void search(String text) => query.value = text;

  void choose(String? value) => category.value = value;

  void toggle(FaqItem item) => openId.value = openId.value == item.id ? null : item.id;

  Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    AppToast.success('Kontak disalin'.tr);
  }
}
