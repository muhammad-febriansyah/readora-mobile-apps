import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' show Get, GetNavigation, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_button.dart';
import 'app_feedback.dart';
import 'app_green_header.dart';
import 'app_refresh.dart';
import 'app_round_button.dart';

/// A page whose top is green and whose white cards stand on the edge of it.
class AppGreenPage extends StatelessWidget {
  const AppGreenPage({
    super.key,
    required this.header,
    required this.children,
    this.greenHeight = 190,
    this.onRefresh,
    this.onEnd,
    this.bottomBar,
    this.backdrop,
    this.statusBar = SystemUiOverlayStyle.light,
  });

  static const _overscroll = 400.0;

  /// Under the status bar, on the green.
  final Widget header;

  /// Below the header, usually [AppPageCard]s.
  final List<Widget> children;

  /// How far the green reaches below the status bar.
  final double greenHeight;
  final Future<bool> Function()? onRefresh;

  /// Near the end of the page.
  final VoidCallback? onEnd;
  final Widget? bottomBar;

  /// Instead of the green.
  final Widget? backdrop;
  final SystemUiOverlayStyle statusBar;

  @override
  Widget build(BuildContext context) {
    final onRefresh = this.onRefresh;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBar,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical && notification.metrics.extentAfter < 400) {
              onEnd?.call();
            }

            return false;
          },
          child: Column(
            children: [
              Expanded(
                child: onRefresh == null
                    ? _page(context, const AlwaysScrollableScrollPhysics())
                    : AppRefresh(onRefresh: onRefresh, builder: _page),
              ),
              ?bottomBar,
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, ScrollPhysics physics) {
    final padding = MediaQuery.paddingOf(context);

    return SingleChildScrollView(
      physics: physics,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: (bottomBar == null ? padding.bottom : 0) + 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -_overscroll,
            left: 0,
            right: 0,
            height: _overscroll + padding.top + greenHeight,
            child: backdrop ?? const AppGreenBackdrop(),
          ),
          Padding(
            padding: EdgeInsets.only(top: padding.top),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [header, ...children]),
          ),
        ],
      ),
    );
  }
}

/// The large title of a tab.
class AppPageTitle extends StatelessWidget {
  const AppPageTitle({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// Back, a short title, and one action.
class AppPageBar extends StatelessWidget {
  const AppPageBar({
    super.key,
    required this.title,
    this.action,
    this.icon = Iconsax.arrow_left_2,
    this.color = AppColors.onPrimary,
    this.buttonColor,
  });

  final String title;
  final Widget? action;
  final IconData icon;
  final Color color;
  final Color? buttonColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        spacing: 8,
        children: [
          AppRoundButton(
            tooltip: 'Kembali'.tr,
            background: buttonColor,
            onTap: Get.back<void>,
            child: Icon(icon, size: 20, color: color),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: color),
              ),
            ),
          ),
          action ?? const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class AppPageCard extends StatelessWidget {
  const AppPageCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.top = 0,
    this.minHeight = 0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double top;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, top, 16, 0),
      child: Material(
        color: AppColors.card,
        borderRadius: AppRadius.heroAll,
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// The title of a card with a short action next to it.
class AppSectionTitle extends StatelessWidget {
  const AppSectionTitle({super.key, required this.title, this.action, this.onAction, this.note});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  /// Plain text in place of the action.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
          ),
        ),
        if (onAction != null && action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(44, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action!),
          )
        else if (note != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(note!, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
          )
        else
          const SizedBox(height: 40),
      ],
    );
  }
}

/// A page or a card that could not be loaded.
class AppLoadError extends StatelessWidget {
  const AppLoadError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Iconsax.wifi,
      title: 'Belum bisa dimuat'.tr,
      description: message,
      action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: onRetry),
    );
  }
}

/// Shown at the end of a list while its next page loads.
class AppLoadingMore extends StatelessWidget {
  const AppLoadingMore({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 18, bottom: 4),
      child: Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
        ),
      ),
    );
  }
}

/// The white bar at the bottom of a page with its main button.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.card,
        boxShadow: [BoxShadow(color: Color(0x2E000000), offset: Offset(0, -10), blurRadius: 30, spreadRadius: -18)],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 14),
        child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: child),
      ),
    );
  }
}
