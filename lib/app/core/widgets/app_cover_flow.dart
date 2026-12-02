import 'package:get/get.dart' show Trans;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../utils/cover_tint.dart';
import 'app_cover.dart';

class AppCoverFlowItem {
  const AppCoverFlowItem({required this.title, required this.url, required this.color, this.heroTag});

  final String title;
  final String? url;
  final Color color;
  final String? heroTag;
}

/// Covers that turn aside as they leave the middle. Swipe or tap a side cover
/// to move, tap the middle one to open it.
///
/// An invisible [PageView] on top handles the gestures, so swiping feels like
/// any other page swipe and [controller] can drive a background too.
class AppCoverFlow extends StatelessWidget {
  const AppCoverFlow({
    super.key,
    required this.items,
    required this.controller,
    required this.activeIndex,
    required this.onChanged,
    required this.onOpen,
  });

  /// Pass this to the [PageController]. A swipe of this part of the screen
  /// moves one cover.
  static const viewportFraction = 0.5;

  static const _designWidth = 390.0;
  static const _coverWidth = 208.0;
  static const _visibleDistance = 3.0;

  /// Angle, distance from the middle in cover widths, and scale of a cover that
  /// is zero, one, two, or three places from the middle.
  static const _angles = [0.0, 42.0, 48.0, 48.0];
  static const _offsets = [0.0, 0.5, 0.837];
  static const _scales = [1.0, 0.76, 0.67, 0.6];

  final List<AppCoverFlowItem> items;
  final PageController controller;
  final int activeIndex;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onOpen;

  /// The position of [controller], also before it is attached.
  static double pageOf(PageController controller, int activeIndex) {
    final isReady = controller.positions.length == 1 && controller.position.hasContentDimensions;

    return isReady ? controller.page ?? activeIndex.toDouble() : activeIndex.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final isStill = MediaQuery.disableAnimationsOf(context);
    final current = activeIndex.clamp(0, items.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final coverWidth = (_coverWidth * constraints.maxWidth / _designWidth).clamp(150.0, 260.0);
        // Room for the shadow under the middle cover.
        final height = coverWidth * 1.5 + 36;

        void moveTo(int index) {
          if (index < 0 || index >= items.length) {
            return;
          }

          if (isStill) {
            controller.jumpToPage(index);
          } else {
            controller.animateToPage(index, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
          }
        }

        return Semantics(
          container: true,
          button: true,
          label: 'Buku @current dari @total'.trParams({'current': '${current + 1}', 'total': '${items.length}'}),
          value: items[current].title,
          increasedValue: items[math.min(current + 1, items.length - 1)].title,
          decreasedValue: items[math.max(current - 1, 0)].title,
          onIncrease: current < items.length - 1 ? () => moveTo(current + 1) : null,
          onDecrease: current > 0 ? () => moveTo(current - 1) : null,
          onTap: () => onOpen(current),
          excludeSemantics: true,
          child: SizedBox(
            height: height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final distance = details.localPosition.dx - constraints.maxWidth / 2;

                if (distance.abs() <= coverWidth / 2) {
                  onOpen(current);
                } else {
                  moveTo(current + distance.sign.toInt());
                }
              },
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) =>
                        _covers(pageOf(controller, current), coverWidth, constraints.maxWidth, isStill),
                  ),
                  PageView.builder(
                    controller: controller,
                    itemCount: items.length,
                    onPageChanged: onChanged,
                    itemBuilder: (_, _) => const SizedBox.expand(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _covers(double page, double coverWidth, double width, bool isStill) {
    final order = [
      for (var index = 0; index < items.length; index++)
        if ((index - page).abs() < _visibleDistance) index,
    ]..sort((a, b) => (b - page).abs().compareTo((a - page).abs()));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final index in order)
          Positioned(
            key: ValueKey(index),
            left: (width - coverWidth) / 2,
            top: 4,
            child: _cover(items[index], index - page, coverWidth, width, isStill),
          ),
      ],
    );
  }

  Widget _cover(AppCoverFlowItem item, double offset, double coverWidth, double width, bool isStill) {
    final distance = offset.abs();
    final angle = isStill ? 0.0 : _at(_angles, distance) * offset.sign * math.pi / 180;
    final focus = (1 - distance).clamp(0.0, 1.0);
    // The third cover slides out past the edge, so covers never pop up or
    // vanish in view. Fading them instead costs a layer per cover.
    final outside = math.max(1.12, (width / 2 + coverWidth * 0.4) / coverWidth);

    return Transform.translate(
      offset: Offset(_at([..._offsets, outside], distance) * offset.sign * coverWidth, 0),
      child: Transform.scale(
        scale: _at(_scales, distance),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 1 / 700)
            ..rotateY(angle),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: CoverTint.deep(item.color).withValues(alpha: 0.15 + 0.4 * focus),
                  offset: Offset(0, 8 + 18 * focus),
                  blurRadius: 16 + 24 * focus,
                  spreadRadius: -4 - 10 * focus,
                ),
              ],
            ),
            // Swiping only moves the finished picture instead of drawing the cover again.
            child: RepaintBoundary(
              child: AppCover(
                title: item.title,
                url: item.url,
                width: coverWidth,
                color: item.color,
                radius: 12,
                heroTag: distance < 0.5 ? item.heroTag : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Reads [values] at a position between two of its items.
  static double _at(List<double> values, double position) {
    final clamped = position.clamp(0.0, values.length - 1.0);
    final from = clamped.floor();
    final to = math.min(from + 1, values.length - 1);

    return values[from] + (values[to] - values[from]) * (clamped - from);
  }
}
