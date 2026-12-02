import 'package:flutter/widgets.dart';

/// Every page scrolls and bounces the same on Android and iOS, also when its
/// content is shorter than the screen. There is no glow or stretch, so only
/// the bounce shows.
class AppScrollBehavior extends ScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;

  /// Desktop scrollbars would cover the content of a phone layout.
  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) => child;
}

/// For places where short content must not move: text inputs, and sheets and
/// dialogs that close by dragging them. Long content still bounces.
class AppScrollOnlyIfNeeded extends StatelessWidget {
  const AppScrollOnlyIfNeeded({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(physics: const BouncingScrollPhysics()),
      child: child,
    );
  }
}
