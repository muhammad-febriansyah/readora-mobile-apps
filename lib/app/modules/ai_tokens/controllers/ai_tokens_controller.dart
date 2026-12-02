import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../core/utils/payment_page.dart';
import '../../../data/models/ai_tokens.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/ai_token_repository.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../../../routes/app_links.dart';

/// Free messages first, tokens after, and where the tokens went.
class AiTokensController extends PagedController<AiTokenEntry> {
  AiTokensController(this._repository, this._checkout, this._auth);

  final AiTokenRepository _repository;
  final CheckoutRepository _checkout;
  final AuthService _auth;

  /// From the first page of the history.
  final summary = Rxn<AiTokenSummary>();
  final packages = <AiTopUpPackage>[].obs;
  bool _isBuying = false;

  /// Only members can buy tokens.
  bool get isMember => _auth.user.value?.membershipName != null;

  @override
  Future<Paged<AiTokenEntry>> fetch(int page) async {
    final result = await _repository.tokens(page: page);

    if (page == 1) {
      summary.value = result.summary;
    }

    return result.history;
  }

  @override
  Object keyOf(AiTokenEntry item) => item.id;

  /// Opens SingaPay, then the order. Returns why the order was refused, or null.
  Future<String?> buy(AiTopUpPackage package) async {
    if (_isBuying) {
      return null;
    }

    _isBuying = true;

    try {
      final order = await _checkout.orderTokens(package.slug);
      final url = order.paymentUrl;

      if (url != null) {
        await PaymentPage.open(url);
      }

      await Get.toNamed<void>(AppLinks.paymentStatus(order.id), arguments: order);
      await reload();

      return null;
    } on ApiException catch (exception) {
      return exception.fieldErrors['package'] ?? exception.message;
    } finally {
      _isBuying = false;
    }
  }

  /// The page still shows the balance when the packages cannot be loaded.
  @override
  Future<void> alsoLoad() async {
    try {
      packages.assignAll(await _repository.packages());
    } on ApiException catch (_) {
      packages.clear();
    }
  }
}
