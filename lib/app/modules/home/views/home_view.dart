import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/home_data.dart';
import '../controllers/home_controller.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_sections.dart';
import 'widgets/home_top.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Obx(() {
          final home = controller.home.value;
          final error = controller.loadError.value;

          if (home == null && error == null) {
            return HomeSkeleton(controller: controller);
          }

          return AppRefresh(
            onRefresh: controller.reload,
            builder: (context, physics) => home != null
                ? _HomeContent(controller: controller, home: home, physics: physics)
                : _HomeError(controller: controller, message: error ?? '', physics: physics),
          );
        }),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.controller, required this.home, required this.physics});

  final HomeController controller;
  final HomeData home;
  final ScrollPhysics physics;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final banner = home.banners.firstOrNull;

    return SingleChildScrollView(
      physics: physics,
      padding: EdgeInsets.only(bottom: padding.bottom + 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeTop(
            controller: controller,
            unread: home.unreadNotifications,
            child: home.featured.isEmpty ? null : HomeHeroCard(controller: controller, featured: home.featured),
          ),
          if (home.isEmpty)
            AppEmptyState(
              icon: Iconsax.book_1,
              title: 'Belum ada buku'.tr,
              description: 'Buku baru akan muncul di sini.'.tr,
            ),
          if (home.continueReading.isNotEmpty)
            HomeContinueSection(items: home.continueReading, onTap: controller.resume),
          if (home.streak case final streak?) HomeStreakCard(streak: streak, onTap: controller.openStreak),
          if (banner != null) HomeBannerCard(banner: banner, onOpen: controller.openBook),
          for (final row in home.rows)
            AppBookRow(
              title: row.categoryName,
              books: row.books,
              onSeeAll: () => controller.openRow(row),
              onOpen: controller.open,
            ),
          if (home.popular.isNotEmpty)
            AppBookRow(
              title: 'Sedang populer'.tr,
              books: home.popular,
              onSeeAll: controller.openPopular,
              onOpen: controller.open,
            ),
          if (home.membershipPrice case final price?) HomeMembershipCard(price: price, onTap: controller.openPlans),
          if (home.newest.isNotEmpty)
            AppBookRow(
              title: 'Baru ditambahkan'.tr,
              books: home.newest,
              onSeeAll: controller.openNewest,
              onOpen: controller.open,
            ),
          if (!home.hasInterests && !home.isEmpty) HomeInterestPrompt(onTap: controller.openInterests),
        ],
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.controller, required this.message, required this.physics});

  final HomeController controller;
  final String message;
  final ScrollPhysics physics;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: physics,
      slivers: [
        SliverToBoxAdapter(child: HomeTop(controller: controller)),
        SliverFillRemaining(
          hasScrollBody: false,
          child: SafeArea(
            top: false,
            child: Center(
              child: AppEmptyState(
                icon: Iconsax.wifi,
                title: 'Beranda belum bisa dimuat'.tr,
                description: message,
                action: AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: controller.load),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
