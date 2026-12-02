import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/services/auth_service.dart';
import 'app_pages.dart';

/// Sends readers without a session to the login page.
///
/// Every page is protected unless it is listed here, so pages that get_cli adds
/// later are safe by default.
class AuthGuard extends GetMiddleware {
  static const _publicRoutes = {
    Routes.SPLASH,
    Routes.ONBOARDING,
    Routes.FORCE_UPDATE,
    Routes.LOGIN,
    Routes.REGISTER,
    Routes.TWO_FACTOR,
    Routes.FORGOT_PASSWORD,
    Routes.FAQ,
    // Privacy policy and terms must be readable before signing up.
    Routes.STATIC_PAGE,
  };

  static List<GetPage<dynamic>> protect(List<GetPage<dynamic>> pages) => [
    for (final page in pages)
      _publicRoutes.contains(page.name) ? page : page.copy(middlewares: [AuthGuard(), ...?page.middlewares]),
  ];

  /// Whether a location such as `/static-page/privacy` needs no session.
  static bool isPublic(String location) {
    final name = _firstSegment(location);

    return _publicRoutes.any((route) => _firstSegment(route) == name);
  }

  @override
  RouteSettings? redirect(String? route) =>
      Get.find<AuthService>().isSignedIn ? null : const RouteSettings(name: Routes.LOGIN);

  static String _firstSegment(String location) => Uri.parse(location).pathSegments.firstOrNull ?? '';
}
