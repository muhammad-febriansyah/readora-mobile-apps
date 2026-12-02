import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/reader_settings.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/models/deep_dive.dart';
import '../../../data/models/home_data.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/ai_token_repository.dart';
import '../../../data/repositories/deep_dive_repository.dart';
import '../../../routes/app_pages.dart';

/// One section at a time, styled like the summary reader.
class DeepDiveController extends GetxController {
  DeepDiveController(this.slug, this._repository, this._tokens, this.settings, this._language, {this.book});

  final String slug;
  final DeepDiveRepository _repository;
  final AiTokenRepository _tokens;
  final ReaderSettings settings;
  final LanguageService _language;

  /// From the book page, for the header.
  final BookItem? book;
  late final Worker _languageWorker;

  final deepDive = Rxn<DeepDive>();
  final lock = Rxn<DeepDiveLock>();
  final error = RxnString();
  final index = 0.obs;
  final isUnlocking = false.obs;

  /// Tokens to open it, and what the reader has.
  final cost = 0.obs;
  final balance = 0.obs;

  DeepDiveSection? get section => deepDive.value?.sections.elementAtOrNull(index.value);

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
      _open(await _repository.show(slug));
    } on ApiException catch (exception) {
      await _refuse(exception);
    }
  }

  Future<void> unlock() async {
    if (isUnlocking.value) {
      return;
    }

    isUnlocking.value = true;

    try {
      _open(await _repository.unlock(slug));
    } on ApiException catch (exception) {
      if (exception.statusCode == 402) {
        await _refuse(exception);
      } else if (!isClosed) {
        AppToast.error('Deep Dive belum bisa dibuka'.tr, message: exception.message);
      }
    } finally {
      if (!isClosed) {
        isUnlocking.value = false;
      }
    }
  }

  void _open(DeepDive loaded) {
    if (isClosed) {
      return;
    }

    deepDive.value = loaded;
    lock.value = null;
    index.value = index.value.clamp(0, loaded.sections.isEmpty ? 0 : loaded.sections.length - 1);
  }

  Future<void> _refuse(ApiException exception) async {
    if (isClosed) {
      return;
    }

    switch (exception.statusCode) {
      case 402:
        // The refusal says what it costs, so a failed lookup can never show it as free.
        if (exception.details case {'token_cost': final tokenCost, 'token_balance': final tokenBalance}) {
          cost.value = tokenCost;
          balance.value = tokenBalance;
        } else {
          await _loadTokens();
        }
        lock.value = exception.code == 'insufficient_tokens' || balance.value < cost.value
            ? DeepDiveLock.notEnoughTokens
            : DeepDiveLock.tokens;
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

  Future<void> _loadTokens() async {
    try {
      final summary = (await _tokens.tokens()).summary;

      if (!isClosed) {
        cost.value = summary.deepDiveCost;
        balance.value = summary.balance;
      }
    } on ApiException catch (_) {
      // The button still works; the server says when it is not enough.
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

  Future<void> openTokens() async {
    await Get.toNamed<void>(Routes.AI_TOKENS);
    await load();
  }

  Future<void> openPlans() async {
    await Get.toNamed<void>(Routes.PLANS);
    await load();
  }
}
