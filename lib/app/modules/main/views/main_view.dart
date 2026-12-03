import 'dart:math';

import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

import '../../../core/services/playback_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../routes/app_links.dart';
import '../../assistant/controllers/assistant_controller.dart';
import '../../assistant/views/assistant_view.dart';
import '../../audio_player/views/widgets/mini_player.dart';
import '../../explore/views/explore_view.dart';
import '../../home/views/home_view.dart';
import '../../library/controllers/library_controller.dart';
import '../../library/views/library_view.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../profile/views/profile_view.dart';
import '../controllers/main_controller.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  /// Some filled iconsax icons, such as `book5`, use the code points of
  /// combining marks and are drawn off-center. Check new icons on a device.
  static const _tabs = [
    (HomeView(), AppNavItem(label: 'Beranda', icon: Iconsax.home, activeIcon: Iconsax.home5)),
    (ExploreView(), AppNavItem(label: 'Jelajah', icon: Iconsax.discover, activeIcon: Iconsax.discover5)),
    (AssistantView(), AppNavItem(label: 'Libbi', icon: Iconsax.magic_star, activeIcon: Iconsax.magic_star5)),
    (LibraryView(), AppNavItem(label: 'Koleksi', icon: Iconsax.menu_board, activeIcon: Iconsax.menu_board5)),
    (ProfileView(), AppNavItem(label: 'Profil', icon: Iconsax.profile_circle, activeIcon: Iconsax.profile_circle5)),
  ];

  /// Other pages change what these tabs show.
  static void _refresh(Widget tab) => switch (tab) {
    LibraryView() => Get.find<LibraryController>().refreshShown(),
    AssistantView() => Get.find<AssistantController>().load(),
    ProfileView() => Get.find<ProfileController>().load(),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    // Creates the controller, which offers the update, then asks for location
    // and notifications. It is put lazily, so nothing else would create it.
    controller;

    return Stack(
      fit: StackFit.expand,
      children: [
        PersistentTabView(
          backgroundColor: AppColors.background,
          navBarOverlap: const NavBarOverlap.full(),
          tabs: [
            for (final (screen, item) in _tabs)
              PersistentTabConfig(
                screen: _PlayerSpace(child: screen),
                item: ItemConfig(icon: Icon(item.activeIcon), title: item.label.tr),
              ),
          ],
          navBarBuilder: (config) => AppBottomNav(
            items: [
              for (final (_, item) in _tabs)
                AppNavItem(label: item.label.tr, icon: item.icon, activeIcon: item.activeIcon),
            ],
            selectedIndex: config.selectedIndex,
            onSelected: (index) {
              config.onItemSelected(index);
              _refresh(_tabs[index].$1);
            },
          ),
        ),
        const _PlayingNow(),
      ],
    );
  }
}

/// Keeps the audio within reach on every tab, above the tab bar.
class _PlayingNow extends StatelessWidget {
  const _PlayingNow();

  @override
  Widget build(BuildContext context) {
    final playback = Get.find<PlaybackService>();

    return Obx(() {
      final summary = playback.summary.value;

      if (summary == null) {
        return const SizedBox.shrink();
      }

      return Positioned(
        left: 16,
        right: 16,
        bottom: max(MediaQuery.viewPaddingOf(context).bottom, 8) + AppBottomNav.height + 8,
        child: _ReportHeight(
          child: MiniPlayerPill(
            playback: playback,
            onOpen: () => Get.toNamed<void>(AppLinks.audioPlayer(slug: summary.book.slug, summaryId: summary.id)),
          ),
        ),
      );
    });
  }
}

/// How much of the bottom the mini player covers, so the end of every tab stays reachable.
final _playerHeight = ValueNotifier<double>(0);

/// Measures the mini player after each layout; its height follows the text size.
class _ReportHeight extends StatefulWidget {
  const _ReportHeight({required this.child});

  final Widget child;

  @override
  State<_ReportHeight> createState() => _ReportHeightState();
}

class _ReportHeightState extends State<_ReportHeight> {
  @override
  void dispose() {
    _playerHeight.value = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = mounted ? context.size?.height : null;

      if (height != null) {
        // The 8 dp gap between the player and the tab bar.
        _playerHeight.value = height + 8;
      }
    });

    return widget.child;
  }
}

/// Adds the mini player to the bottom padding a tab already gets for the tab bar.
class _PlayerSpace extends StatelessWidget {
  const _PlayerSpace({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: _playerHeight,
      child: child,
      builder: (context, extra, child) {
        if (extra == 0) {
          return child!;
        }

        final media = MediaQuery.of(context);

        return MediaQuery(
          data: media.copyWith(padding: media.padding.copyWith(bottom: media.padding.bottom + extra)),
          child: child!,
        );
      },
    );
  }
}
