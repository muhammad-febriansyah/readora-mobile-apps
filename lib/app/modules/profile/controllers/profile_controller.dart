import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';
import '../../../routes/app_links.dart';
import '../../../routes/app_pages.dart';

class ProfileController extends GetxController {
  ProfileController(this.auth, this._repository, this.language);

  final AuthService auth;
  final AccountRepository _repository;
  final LanguageService language;

  /// Null until the first successful load. The page shows the account without it.
  final overview = Rxn<AccountOverview>();
  int _request = 0;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() => _fetch();

  /// Pull to refresh. Keeps what is on screen when it fails.
  Future<bool> reload() async {
    final [message, _] = await Future.wait([_fetch(), auth.refreshUser().then((_) => null)]);

    if (message != null) {
      AppToast.error('Gagal memuat ulang'.tr, message: message);
    }

    return message == null;
  }

  Future<String?> _fetch() async {
    final request = ++_request;

    if (!auth.isSignedIn) {
      return null;
    }

    try {
      final loaded = await _repository.overview();

      if (!isClosed && request == _request) {
        overview.value = loaded;
      }

      return null;
    } on ApiException catch (exception) {
      return isClosed || request != _request ? null : exception.message;
    }
  }

  /// Opens a page that may change what the profile shows.
  Future<void> _open(String route) async {
    await Get.toNamed<void>(route);
    await _fetch();
  }

  Future<void> openEdit() => _open(Routes.EDIT_PROFILE);

  Future<void> openMembership() => _open(Routes.SEATS);

  Future<void> openPlans() async {
    await _open(Routes.PLANS);
    await auth.refreshUser();
  }

  Future<void> openActivity() => _open(Routes.STREAK);

  Future<void> openInterests() => _open(Routes.INTERESTS);

  Future<void> openOrders() => _open(Routes.ORDERS);

  Future<void> openLeaderboard() => _open(Routes.LEADERBOARD);

  Future<void> openAiTokens() => _open(Routes.AI_TOKENS);

  void openAffiliate() => Get.toNamed<void>(Routes.AFFILIATE);

  Future<void> openNotifications() => _open(Routes.NOTIFICATIONS);

  void openHelp() => Get.toNamed<void>(Routes.FAQ);

  void openBlog() => Get.toNamed<void>(Routes.BLOG);

  void openBlockedUsers() => Get.toNamed<void>(Routes.BLOCKED_USERS);

  void openPage(String slug) => Get.toNamed<void>(AppLinks.staticPage(slug));

  void openVerifyEmail() => Get.toNamed<void>(Routes.VERIFY_EMAIL);

  void openChangePassword() => Get.toNamed<void>(Routes.CHANGE_PASSWORD);

  void openDeleteAccount() => Get.toNamed<void>(Routes.DELETE_ACCOUNT);

  void openLogin() => Get.toNamed<void>(Routes.LOGIN);

  /// The message of the server when the code is refused.
  Future<String?> redeem(String code) async {
    try {
      await _repository.redeem(code);
    } on ApiException catch (exception) {
      return exception.fieldErrors['code'] ?? exception.message;
    }

    AppToast.success('Kamu bergabung ke paket keluarga'.tr);
    await (auth.refreshUser(), _fetch()).wait;

    return null;
  }

  Future<void> logout() async {
    final isConfirmed = await AppDialog.confirm(
      title: 'Keluar dari akun?'.tr,
      message: 'Kamu bisa masuk lagi kapan saja.'.tr,
      confirmLabel: 'Keluar dari akun'.tr,
      isDestructive: true,
    );

    if (isConfirmed) {
      AppToast.success('Kamu sudah keluar'.tr);
      await auth.logout();
    }
  }
}
