import 'package:get/get.dart' show Trans;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

/// Pull to refresh for any scrolling page. Give the `physics` from [builder] to
/// the vertical scroll view, also when its content is shorter than the screen.
///
/// [onRefresh] returns whether it worked. It shows its own error message.
class AppRefresh extends StatelessWidget {
  const AppRefresh({super.key, required this.onRefresh, required this.builder});

  static const _triggerOffset = 72.0;
  static const _minimumDuration = Duration(milliseconds: 600);

  final Future<bool> Function() onRefresh;
  final Widget Function(BuildContext context, ScrollPhysics physics) builder;

  /// A fast answer still shows the spinner long enough to notice.
  Future<IndicatorResult> _run() async {
    final (isSuccess, _) = await (onRefresh(), Future<void>.delayed(_minimumDuration)).wait;

    return isSuccess ? IndicatorResult.success : IndicatorResult.fail;
  }

  @override
  Widget build(BuildContext context) {
    return EasyRefresh.builder(
      // Carousels and rows inside the page scroll sideways and never refresh it.
      triggerAxis: Axis.vertical,
      scrollBehaviorBuilder: (_) => ScrollConfiguration.of(context),
      header: BuilderHeader(
        triggerOffset: _triggerOffset,
        clamping: false,
        position: IndicatorPosition.above,
        // The indicator keeps clear of the status bar itself, so the pull stays short.
        safeArea: false,
        hapticFeedback: true,
        processedDuration: const Duration(milliseconds: 500),
        builder: (context, state) => _RefreshIndicator(state: state),
      ),
      onRefresh: _run,
      childBuilder: builder,
    );
  }
}

class _RefreshIndicator extends StatelessWidget {
  const _RefreshIndicator({required this.state});

  static const _size = 40.0;

  final IndicatorState state;

  @override
  Widget build(BuildContext context) {
    final pulled = (state.offset / state.triggerOffset).clamp(0.0, 1.0);

    if (pulled == 0) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: SizedBox(
        height: MediaQuery.paddingOf(context).top + state.offset,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: state.offset,
            child: OverflowBox(
              minHeight: _size,
              maxHeight: _size,
              child: Opacity(
                opacity: pulled,
                child: Container(
                  width: _size,
                  height: _size,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.floating,
                  ),
                  child: _symbol(pulled),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _symbol(double pulled) {
    final isDone = state.mode == IndicatorMode.processed || state.mode == IndicatorMode.done;

    if (isDone) {
      return state.result == IndicatorResult.fail
          ? const Icon(Iconsax.close_circle, size: 22, color: AppColors.destructive)
          : const Icon(Iconsax.tick_circle, size: 22, color: AppColors.primary);
    }

    final isRunning = state.mode == IndicatorMode.ready || state.mode == IndicatorMode.processing;

    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(
        // Fills up with the pull, then spins.
        value: isRunning ? null : pulled,
        strokeWidth: 2.5,
        color: AppColors.primary,
        semanticsLabel: isRunning ? 'Memuat ulang'.tr : null,
      ),
    );
  }
}
