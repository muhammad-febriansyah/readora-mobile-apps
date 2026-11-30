import 'package:cupertino_ui/cupertino_ui.dart' show DefaultCupertinoLocalizations;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import 'app/core/theme/app_theme.dart';
import 'app/routes/app_pages.dart';

void main() {
  runApp(const ReadoraApp());
}

class ReadoraApp extends StatelessWidget {
  const ReadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: GetMaterialApp(
        title: 'Readora',
        debugShowCheckedModeBanner: false,
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],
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
