import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show DefaultCupertinoLocalizations;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import 'app/core/config/app_config.dart';
import 'app/core/i18n/app_translations.dart';
import 'app/core/services/activity_tracker.dart';
import 'app/core/services/app_preferences.dart';
import 'app/core/services/app_update_service.dart';
import 'app/core/services/auth_service.dart';
import 'app/core/services/language_service.dart';
import 'app/core/services/location_service.dart';
import 'app/core/services/playback_service.dart';
import 'app/core/services/push_service.dart';
import 'app/core/services/reader_settings.dart';
import 'app/core/services/site_service.dart';
import 'app/core/theme/app_scroll_behavior.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/providers/api_client.dart';
import 'app/data/repositories/account_repository.dart';
import 'app/data/repositories/reading_repository.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/auth_guard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(isOptional: true);
  final preferences = Get.put(await AppPreferences.load(), permanent: true);
  final config = Get.put(AppConfig.fromEnv(dotenv.env), permanent: true);
  final language = Get.put(LanguageService(preferences), permanent: true);
  final api = Get.put(createApiClient(config, language: () => language.current.value.code), permanent: true);
  Get.put(ReaderSettings(preferences), permanent: true);
  final site = Get.put(SiteService(api: api, config: config, preferences: preferences), permanent: true);
  final auth = Get.put(AuthService(api: api, config: config, preferences: preferences), permanent: true);
  final reading = ReadingRepository(api);
  final tracker = Get.put(ActivityTracker(reading), permanent: true);
  final account = AccountRepository(api);
  Get.put(LocationService(account: account, auth: auth, preferences: preferences), permanent: true);
  final push = Get.put(
    PushService(account: account, auth: auth, language: language, preferences: preferences),
    permanent: true,
  );
  final (playback, update, _, _) = await (
    PlaybackService.start(repository: reading, tracker: tracker, config: config),
    AppUpdateService.start(site: site, preferences: preferences),
    auth.restore(),
    site.restoreLogo(),
  ).wait;
  Get.put(playback, permanent: true);
  Get.put(update, permanent: true);

  // Audio belongs to the reader who is signed in.
  ever(auth.user, (user) {
    if (user == null) {
      playback.close();
    }
  });

  // Not awaited: the app opens with the last known settings and profile.
  unawaited(site.refreshSettings());
  unawaited(auth.refreshUser());

  // Every start and every hot restart begins with the splash screen.
  runApp(const ReadoraApp(initialRoute: Routes.SPLASH));

  // After runApp, so Firebase never delays the first frame.
  unawaited(push.start());
}

class ReadoraApp extends StatelessWidget {
  const ReadoraApp({super.key, this.initialRoute = AppPages.INITIAL});

  static final _pages = AuthGuard.protect(AppPages.routes);

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: GetMaterialApp(
        title: 'Readora',
        debugShowCheckedModeBanner: false,
        initialRoute: initialRoute,
        getPages: _pages,
        translations: AppTranslations(),
        scrollBehavior: const AppScrollBehavior(),
        localizationsDelegates: const [DefaultMaterialLocalizations.delegate, DefaultCupertinoLocalizations.delegate],
        builder: (context, child) => _MaterialUiScope(child: child!),
      ),
    );
  }
}

/// GetX 4.7.3 still builds on the Material library inside Flutter, so its
/// `GetMaterialApp` cannot take a material_ui theme. This gives every page the
/// material_ui theme and messenger. Remove it once GetX supports material_ui
/// and pass `theme: AppTheme.light` to `GetMaterialApp` instead.
/// See https://github.com/jonataslaw/getx/issues/3494.
class _MaterialUiScope extends StatelessWidget {
  const _MaterialUiScope({required this.child});

  static final _theme = AppTheme.light;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _theme,
      child: ScaffoldMessenger(child: child),
    );
  }
}
