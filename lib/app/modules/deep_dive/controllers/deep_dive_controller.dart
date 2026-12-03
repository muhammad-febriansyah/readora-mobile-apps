import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/reader_settings.dart';
import '../../../data/models/deep_dive.dart';
import '../../../data/models/home_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/deep_dive_repository.dart';
import '../../../routes/app_pages.dart';

/// One section at a time, styled like the summary reader. Free for members.
class DeepDiveController extends GetxController {
  DeepDiveController(this.slug, this._repository, this.settings, this._language, {this.book});

  final String slug;
  final DeepDiveRepository _repository;
  final ReaderSettings settings;
  final LanguageService _language;

  /// From the book page, for the header.
  final BookItem? book;
  late final Worker _languageWorker;

  final deepDive = Rxn<DeepDive>();
  final lock = Rxn<DeepDiveLock>();
  final error = RxnString();
  final index = 0.obs;

  bool get isLast => index.value >= (deepDive.value?.sections.length ?? 1) - 1;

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
      final loaded = await _repository.show(slug);

      if (isClosed) {
        return;
      }

      deepDive.value = loaded;
      lock.value = null;
      index.value = index.value.clamp(0, loaded.sections.isEmpty ? 0 : loaded.sections.length - 1);
    } on ApiException catch (exception) {
      if (isClosed) {
        return;
      }

      switch (exception.statusCode) {
        case 403:
          lock.value = DeepDiveLock.members;
        case 404:
          lock.value = DeepDiveLock.missing;
        default:
          if (deepDive.value == null) {
            error.value = exception.message;
          }
      }
    }
  }

  void show(int value) => index.value = value;

  void previous() => index.value = (index.value - 1).clamp(0, index.value);

  void next() {
    if (isLast) {
      Get.back<void>();
    } else {
      index.value++;
    }
  }

  Future<void> openPlans() async {
    await Get.toNamed<void>(Routes.PLANS);
    await load();
  }
}
