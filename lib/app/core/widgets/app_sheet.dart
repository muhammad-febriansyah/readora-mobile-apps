import 'package:get/get.dart' show Get, GetNavigation;
import 'package:material_ui/material_ui.dart';

import '../theme/app_scroll_behavior.dart';

/// Bottom sheets that need no context. They cover the tab bar and move above
/// the keyboard.
abstract final class AppSheet {
  /// Almost as tall as the screen, for pages with their own scrolling. The
  /// content handles the keyboard itself.
  static Future<T?> showTall<T>({required String title, required WidgetBuilder builder}) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.96,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            Expanded(child: builder(context)),
          ],
        ),
      ),
    );
  }

  /// Without a [title] the content brings its own heading.
  static Future<T?> show<T>({required WidgetBuilder builder, String? title}) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                ),
              Flexible(
                child: AppScrollOnlyIfNeeded(child: SingleChildScrollView(child: builder(context))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
