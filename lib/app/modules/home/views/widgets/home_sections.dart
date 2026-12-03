import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/rupiah.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';

/// Summaries the reader has started, the latest first.
class HomeContinueSection extends StatelessWidget {
  const HomeContinueSection({super.key, required this.items, required this.onTap});

  final List<ContinueReading> items;
  final ValueChanged<ContinueReading> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        spacing: 10,
        children: [for (final item in items) _ContinueCard(item: item, onTap: () => onTap(item))],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.item, required this.onTap});

  final ContinueReading item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final minutes = '${item.minutesLeft}';

    return Semantics(
      button: true,
      label: 'Lanjutkan @title, @percent persen, sisa @minutes menit'.trParams({
        'title': item.book.title,
        'percent': '${item.percent}',
        'minutes': minutes,
      }),
      excludeSemantics: true,
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(
          spacing: 14,
          children: [
            AppCover(title: item.book.title, url: item.book.coverUrl, width: 48, radius: AppRadius.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sisa @minutes menit'.trParams({'minutes': minutes}),
                    style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                  ),
                  Text(item.book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: AppRadius.fullAll,
                    child: LinearProgressIndicator(
                      value: item.percent / 100,
                      minHeight: 4,
                      color: AppColors.primary,
                      backgroundColor: AppColors.mutedSurface,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              child: const Icon(Iconsax.play, size: 18, color: AppColors.onAccent),
            ),
          ],
        ),
      ),
    );
  }
}

/// A banner from the admin: its image, or its text when there is none.
class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({super.key, required this.banner, required this.onOpen});

  final HomeBanner banner;
  final ValueChanged<BookItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final imageUrl = Get.find<AppConfig>().mediaUrl(banner.imageUrl);
    final slug = banner.bookSlug;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Semantics(
        button: slug != null,
        child: Material(
          color: AppColors.accent,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: slug == null ? null : () => onOpen(BookItem(slug: slug, title: banner.title)),
            child: imageUrl == null
                ? _text(context)
                : Image.network(
                    imageUrl,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    semanticLabel: banner.title,
                    errorBuilder: (context, _, _) => _text(context),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final body = banner.body;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(banner.title, style: text.titleMedium?.copyWith(color: AppColors.onAccent)),
          if (body != null) Text(body, style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground)),
        ],
      ),
    );
  }
}

/// The running streak with the last seven days.
class HomeStreakCard extends StatelessWidget {
  const HomeStreakCard({super.key, required this.streak, required this.onTap});

  static const _weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  final HomeStreak streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: AppCard(
            padding: const EdgeInsets.all(16),
            onTap: onTap,
            child: Column(
              spacing: 16,
              children: [
                Row(
                  spacing: 14,
                  children: [
                    const AppIconTile(icon: Iconsax.flash),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Streak @count hari'.trParams({'count': '${streak.currentDays}'}),
                            style: text.titleSmall,
                          ),
                          Text(
                            streak.isDoneToday
                                ? 'Hari ini sudah membaca. Sampai besok!'.tr
                                : 'Baca hari ini supaya tidak putus.'.tr,
                            style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
                  ],
                ),
                ExcludeSemantics(
                  // Seven labels share one line, so they only grow a little.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: Row(
                      children: [
                        for (final (index, day) in streak.days.indexed)
                          Expanded(
                            child: _StreakDay(
                              label: _weekdays[day.weekday - 1].tr,
                              isDone: day.isDone,
                              isToday: index == streak.days.length - 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakDay extends StatelessWidget {
  const _StreakDay({required this.label, required this.isDone, required this.isToday});

  final String label;
  final bool isDone;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 5,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone ? AppColors.primary : AppColors.mutedSurface,
            border: isToday && !isDone ? Border.all(color: AppColors.primary, width: 1.5) : null,
          ),
          child: isDone
              ? const Icon(Iconsax.tick_circle, size: 16, color: AppColors.onPrimary)
              : isToday
              ? const Icon(Iconsax.flash, size: 15, color: AppColors.primary)
              : null,
        ),
        Text(
          label,
          maxLines: 1,
          style: GoogleFonts.poppins(
            fontSize: 11,
            height: 1.3,
            fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
            color: isToday ? AppColors.primary : AppColors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

/// One invitation to subscribe, only for readers without a membership.
class HomeMembershipCard extends StatelessWidget {
  const HomeMembershipCard({super.key, required this.price, required this.onTap});

  final int price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: ClipRRect(
        borderRadius: AppRadius.heroAll,
        child: ColoredBox(
          color: AppColors.primary,
          child: Stack(
            children: [
              const Positioned.fill(
                child: AppBookPattern(
                  color: Colors.transparent,
                  patternColor: Color(0x14FFFFFF),
                  child: SizedBox.shrink(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Baca semua ringkasan sampai selesai'.tr,
                      style: text.titleMedium?.copyWith(color: AppColors.onPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Termasuk audio dan Libbi, mulai @price.'.trParams({'price': Rupiah.format(price)}),
                      style: text.bodyMedium?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.82)),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Lihat paket'.tr,
                      icon: Iconsax.crown_1,
                      variant: AppButtonVariant.outline,
                      onPressed: onTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeInterestPrompt extends StatelessWidget {
  const HomeInterestPrompt({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: AppRadius.lgAll),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mau rekomendasi yang lebih pas?'.tr, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Pilih topik yang kamu suka, beranda akan menyesuaikan.'.tr,
              style: GoogleFonts.poppins(textStyle: text.bodyMedium, color: AppColors.mutedForeground),
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Pilih minat'.tr, icon: Iconsax.heart, onPressed: onTap),
          ],
        ),
      ),
    );
  }
}
