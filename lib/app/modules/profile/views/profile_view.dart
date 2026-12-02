import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/rupiah.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/account.dart';
import '../../../data/models/app_user.dart';
import '../controllers/profile_controller.dart';
import 'widgets/redeem_sheet.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  Future<void> _openSettings() async {
    final action = await AppSheet.show<VoidCallback>(
      title: 'Pengaturan akun'.tr,
      builder: (context) {
        AppMenuTile tile(IconData icon, String label, VoidCallback action, {bool isDestructive = false}) => AppMenuTile(
          icon: icon,
          label: label,
          isDestructive: isDestructive,
          onTap: () => Navigator.of(context).pop(action),
        );

        return Column(
          children: [
            tile(Iconsax.lock_1, 'Ubah kata sandi'.tr, controller.openChangePassword),
            tile(Iconsax.user_remove, 'Pengguna diblokir'.tr, controller.openBlockedUsers),
            tile(Iconsax.shield_tick, 'Kebijakan privasi'.tr, () => controller.openPage('privacy')),
            tile(Iconsax.document_text, 'Syarat dan ketentuan'.tr, () => controller.openPage('terms')),
            tile(Iconsax.logout, 'Keluar dari akun'.tr, controller.logout),
            tile(Iconsax.trash, 'Hapus akun'.tr, controller.openDeleteAccount, isDestructive: true),
          ],
        );
      },
    );

    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.auth.user.value;

      if (user == null) {
        return AppGreenPage(
          greenHeight: 130,
          header: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: AppPageTitle(title: 'Profil'.tr),
          ),
          children: [
            AppPageCard(
              child: AppEmptyState(
                icon: Iconsax.user,
                title: 'Kamu belum masuk'.tr,
                description: 'Masuk untuk menyimpan buku dan melanjutkan bacaan.'.tr,
                action: AppButton(label: 'Masuk'.tr, icon: Iconsax.login_1, onPressed: controller.openLogin),
              ),
            ),
          ],
        );
      }

      final overview = controller.overview.value;

      return AppGreenPage(
        greenHeight: 250,
        onRefresh: controller.reload,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageTitle(
              title: 'Profil'.tr,
              action: AppRoundButton(
                tooltip: 'Pengaturan akun'.tr,
                onTap: _openSettings,
                child: const Icon(Iconsax.setting_2, size: 20, color: AppColors.onPrimary),
              ),
            ),
            _Person(user: user, avatarUrl: controller.auth.avatarUrl, onEdit: controller.openEdit),
          ],
        ),
        children: [
          _membership(user, overview),
          if (!user.isEmailVerified)
            AppPageCard(
              top: 12,
              padding: const EdgeInsets.all(14),
              child: AppAlert(
                title: 'Email belum diverifikasi'.tr,
                description: 'Verifikasi email supaya kamu bisa berkomentar.'.tr,
                action: AppButton(
                  label: 'Verifikasi sekarang'.tr,
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.outline,
                  onPressed: controller.openVerifyEmail,
                ),
              ),
            ),
          _Stats(overview: overview, onTap: controller.openActivity),
          _Menu(
            children: [
              AppMenuTile(icon: Iconsax.chart_2, label: 'Aktivitas baca'.tr, onTap: controller.openActivity),
              AppMenuTile(
                icon: Iconsax.heart,
                label: 'Minat baca'.tr,
                value: overview == null || overview.interestsCount == 0
                    ? null
                    : '@count topik'.trParams({'count': '${overview.interestsCount}'}),
                onTap: controller.openInterests,
              ),
              if (overview != null && overview.membership == null)
                AppMenuTile(
                  icon: Iconsax.ticket,
                  label: 'Tukar kode keluarga'.tr,
                  onTap: () => RedeemSheet.show(controller),
                ),
              AppMenuTile(icon: Iconsax.receipt_2, label: 'Pesanan'.tr, onTap: controller.openOrders),
              AppMenuTile(icon: Iconsax.cup, label: 'Papan peringkat'.tr, onTap: controller.openLeaderboard),
              AppMenuTile(icon: Iconsax.coin, label: 'Token Libbi'.tr, onTap: controller.openAiTokens),
              AppMenuTile(icon: Iconsax.gift, label: 'Afiliasi'.tr, onTap: controller.openAffiliate),
            ],
          ),
          _Menu(
            children: [
              AppMenuTile(
                icon: Iconsax.global,
                label: 'Bahasa'.tr,
                value: controller.language.current.value.label,
                onTap: AppLanguageSheet.show,
              ),
              AppMenuTile(
                icon: Iconsax.notification,
                label: 'Notifikasi'.tr,
                badge: overview?.unreadNotifications ?? 0,
                onTap: controller.openNotifications,
              ),
              AppMenuTile(icon: Iconsax.document_text, label: 'Blog'.tr, onTap: controller.openBlog),
              AppMenuTile(icon: Iconsax.message_question, label: 'Bantuan'.tr, onTap: controller.openHelp),
            ],
          ),
        ],
      );
    });
  }

  Widget _membership(AppUser user, AccountOverview? overview) {
    if (overview == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.hero)),
          child: ColoredBox(
            color: AppColors.card,
            child: Padding(
              padding: EdgeInsets.all(18),
              child: AppSkeleton(width: double.infinity, height: 92, radius: AppRadius.lg),
            ),
          ),
        ),
      );
    }

    final membership = overview.membership;

    if (membership != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: AppMemberCard(
          heading: 'Kartu anggota'.tr,
          title: membership.plan,
          subtitle: membershipPeriod(membership),
          hasOutline: true,
          trailing: _CardButton(label: 'Kelola'.tr, onTap: controller.openMembership),
        ),
      );
    }

    final price = overview.priceFrom;

    return AppPageCard(
      child: Column(
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: const Color(0xFFFFF1D6), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Iconsax.crown_1, size: 24, color: Color(0xFF8A4B08)),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final text = Theme.of(context).textTheme;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Akun gratis'.tr, style: text.titleMedium),
                        Text(
                          'Baru bisa baca bab pertama'.tr,
                          style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          AppButton(
            label: price == null
                ? 'Lihat paket'.tr
                : 'Lihat paket, mulai @price'.trParams({'price': Rupiah.format(price)}),
            isExpanded: true,
            onPressed: controller.openPlans,
          ),
        ],
      ),
    );
  }

  static String membershipPeriod(MembershipInfo membership) => switch (membership) {
    MembershipInfo(:final sharedBy?) => 'Dibagikan oleh @name'.trParams({'name': sharedBy}),
    MembershipInfo(:final endsAt?) => 'Sampai @date'.trParams({'date': DateText.dayMonthYear(endsAt)}),
    _ => 'Berlaku selamanya'.tr,
  };
}

class _CardButton extends StatelessWidget {
  const _CardButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.card,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.user, required this.avatarUrl, required this.onEdit});

  final AppUser user;
  final String? avatarUrl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 18),
      child: Row(
        spacing: 14,
        children: [
          AppAvatar(name: user.name, imageUrl: avatarUrl, size: 60),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 19,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.onPrimary.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          AppHeaderPill(label: 'Edit'.tr, isSelected: false, onTap: onEdit),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.overview, required this.onTap});

  final AccountOverview? overview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final overview = this.overview;
    final text = Theme.of(context).textTheme;

    return AppPageCard(
      top: 12,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          child: Row(
            children: [
              for (final (value, label) in [
                (overview == null ? null : '${overview.streakDays}', 'hari streak'.tr),
                (overview == null ? null : '${overview.completedCount}', 'selesai'.tr),
                (overview == null ? null : DateText.length(overview.monthSeconds), 'bulan ini'.tr),
              ])
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      spacing: 2,
                      children: [
                        if (value == null)
                          const AppSkeleton(width: 44, height: 22)
                        else
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value,
                              style: GoogleFonts.poppins(
                                fontSize: 19,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppPageCard(
      top: 12,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(children: children),
    );
  }
}
