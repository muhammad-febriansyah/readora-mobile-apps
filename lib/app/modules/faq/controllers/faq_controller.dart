import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/site_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../data/models/account.dart';
import '../../../data/repositories/account_repository.dart';

/// Frequently asked questions and how to reach Readora.
class FaqController extends PagedController<FaqItem> {
  FaqController(this._repository, this.site, this.language);

  final AccountRepository _repository;
  final SiteService site;
  final LanguageService language;

  final openId = RxnInt();

  @override
  Future<Paged<FaqItem>> fetch(int page) async {
    final items = await _repository.faqs();

    return Paged(items: items, page: 1, lastPage: 1, total: items.length);
  }

  @override
  Object keyOf(FaqItem item) => item.id;

  void toggle(FaqItem item) => openId.value = openId.value == item.id ? null : item.id;

  Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    AppToast.success('Kontak disalin'.tr);
  }
}
