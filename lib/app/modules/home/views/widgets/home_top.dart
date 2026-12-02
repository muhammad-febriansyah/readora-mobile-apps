import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../controllers/home_controller.dart';

/// The green header with books drawn on it. [child] is a card that hangs over
/// its lower edge.
class HomeTop extends StatelessWidget {
  const HomeTop({super.key, required this.controller, this.unread = 0, this.child});

  static const _barHeight = 64.0;

  /// How much green shows behind the card.
  static const _behindCard = 210.0;

  /// Also colors what shows when the page is pulled down.
  static const _overscroll = 400.0;

  final HomeController controller;
  final int unread;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    final greenHeight = statusBar + _barHeight + (child == null ? 16 : _behindCard);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -_overscroll,
          left: 0,
          right: 0,
          height: greenHeight + _overscroll,
          child: const ClipRect(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primary, AppColors.primary, AppColors.primaryDark],
                  stops: [0, 0.6, 1],
                ),
              ),
              child: AppBookPattern(
                color: Colors.transparent,
                patternColor: Color(0x14FFFFFF),
                child: SizedBox.shrink(),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: statusBar),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _barHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: _Bar(controller: controller, unread: unread),
              ),
            ),
            if (child case final card?)
              Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 0), child: card)
            else
              const SizedBox(height: 16),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.controller, required this.unread});

  final HomeController controller;
  final int unread;

  static String _greeting(int hour) => switch (hour) {
    >= 4 && < 11 => 'Selamat pagi',
    >= 11 && < 15 => 'Selamat siang',
    >= 15 && < 18 => 'Selamat sore',
    _ => 'Selamat malam',
  };

  @override
  Widget build(BuildContext context) {
    // The buttons keep their size, so very large text only shortens the name.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Obx(() {
              final user = controller.auth.user.value;

              return Row(
                spacing: 10,
                children: [
                  AppAvatar(name: user?.name ?? '', imageUrl: controller.auth.avatarUrl, size: 44),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(DateTime.now().hour).tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.35,
                            color: AppColors.onPrimary.withValues(alpha: 0.78),
                          ),
                        ),
                        AppFittingName(
                          name: user?.name ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
          const AppLanguageButton(),
          AppRoundButton(
            tooltip: 'Cari buku'.tr,
            onTap: controller.openSearch,
            child: const Icon(Iconsax.search_normal_1, size: 20, color: AppColors.onPrimary),
          ),
          AppRoundButton(
            tooltip: unread > 0 ? 'Notifikasi, ada yang baru'.tr : 'Notifikasi'.tr,
            onTap: controller.openNotifications,
            badge: unread,
            child: const Icon(Iconsax.notification, size: 20, color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }
}

/// The shape of the page while it loads for the first time.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final coverWidth = (208 * (MediaQuery.sizeOf(context).width - 32) / 390).clamp(150.0, 260.0);

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: HomeTop(
        controller: controller,
        child: Semantics(
          label: 'Memuat beranda'.tr,
          child: Material(
            color: AppColors.card,
            borderRadius: AppRadius.heroAll,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Row(children: [AppSkeleton(width: 120, height: 22)]),
                  const SizedBox(height: 18),
                  AppSkeleton(width: coverWidth, height: coverWidth * 1.5),
                  const SizedBox(height: 40),
                  const AppSkeleton(width: 190, height: 22),
                  const SizedBox(height: 10),
                  const AppSkeleton(width: 120, height: 14),
                  const SizedBox(height: 40),
                  const AppSkeleton(width: double.infinity, height: 48, radius: AppRadius.full),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
