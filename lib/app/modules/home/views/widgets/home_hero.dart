import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/cover_tint.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../controllers/home_controller.dart';

/// The white card over the header: the carousel, and the book in its middle.
class HomeHeroCard extends StatelessWidget {
  const HomeHeroCard({super.key, required this.controller, required this.featured});

  final HomeController controller;
  final List<FeaturedBook> featured;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tints = [for (final item in featured) CoverTint.soft(item.color)];

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.heroAll,
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), offset: Offset(0, 12), blurRadius: 24, spreadRadius: -12),
        ],
      ),
      child: Material(
        color: AppColors.card,
        borderRadius: AppRadius.heroAll,
        // The covers at the sides end at the edge of the card.
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: controller.pageController,
                  builder: (context, _) => _Backdrop(
                    color: CoverTint.between(
                      tints,
                      AppCoverFlow.pageOf(controller.pageController, controller.activeIndex.value),
                    ),
                  ),
                ),
              ),
            ),
            Obx(() {
              final index = controller.activeIndex.value.clamp(0, featured.length - 1);
              final item = featured[index];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                    child: Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              'Untuk kamu'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleLarge?.copyWith(fontSize: 18),
                            ),
                          ),
                        ),
                        ExcludeSemantics(
                          child: Text(
                            '@current dari @total'.trParams({'current': '${index + 1}', 'total': '${featured.length}'}),
                            style: text.bodySmall?.copyWith(color: AppColors.foreground.withValues(alpha: 0.68)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppCoverFlow(
                    items: [
                      for (final item in featured)
                        AppCoverFlowItem(
                          title: item.book.title,
                          url: item.book.coverUrl,
                          color: item.color,
                          heroTag: HomeController.featuredTag(item.book),
                        ),
                    ],
                    controller: controller.pageController,
                    activeIndex: index,
                    onChanged: (index) => controller.activeIndex.value = index,
                    onOpen: (index) => controller.openFeatured(featured[index].book),
                  ),
                  _ActiveBook(
                    item: item,
                    index: index,
                    count: featured.length,
                    onOpen: () => controller.openFeatured(item.book),
                    onRead: () => controller.read(item),
                    onListen: () => controller.listen(item),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Takes the color of the cover in the middle while the reader swipes.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color, Color.lerp(color, AppColors.card, 0.6)!, AppColors.card],
          stops: const [0, 0.38, 0.66, 0.9],
        ),
      ),
    );
  }
}

/// The title, position, and actions of the book in the middle.
class _ActiveBook extends StatelessWidget {
  const _ActiveBook({
    required this.item,
    required this.index,
    required this.count,
    required this.onOpen,
    required this.onRead,
    required this.onListen,
  });

  static const _titleSize = 21.0;
  static const _titleHeight = 1.25;
  static const _authorSize = 13.0;

  final FeaturedBook item;
  final int index;
  final int count;

  /// The only action while the book has no summary yet.
  final VoidCallback onOpen;
  final VoidCallback onRead;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // Long titles take two lines. The room is always kept, so nothing below jumps.
    final textHeight = scaler.scale(_titleSize) * _titleHeight * 2 + scaler.scale(_authorSize) * 1.5 + 12;
    final reading = item.reading;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: textHeight,
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey(item.book.slug),
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  Text(
                    item.book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: _titleSize,
                      height: _titleHeight,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: AppColors.foreground,
                    ),
                  ),
                  if (item.book.authors.isNotEmpty)
                    Text(
                      item.book.authorLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: _authorSize, height: 1.4, color: AppColors.mutedForeground),
                    ),
                ],
              ),
            ),
          ),
          if (count > 1) ...[
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: _Dots(count: count, index: index, color: CoverTint.deep(item.color)),
            ),
          ],
          const SizedBox(height: 20),
          if (reading == null)
            AppButton(label: 'Lihat buku'.tr, icon: Iconsax.book_1, isExpanded: true, onPressed: onOpen)
          else
            Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 4,
                  child: AppButton(
                    label: item.canReadFull
                        ? 'Baca @minutes menit'.trParams({'minutes': '${reading.minutes}'})
                        : 'Baca preview'.tr,
                    icon: Iconsax.book_1,
                    isExpanded: true,
                    onPressed: onRead,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: AppButton(
                    label: 'Dengar'.tr,
                    icon: Iconsax.headphone,
                    variant: AppButtonVariant.outline,
                    isExpanded: true,
                    onPressed: onListen,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.color});

  final int count;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        for (var dot = 0; dot < count; dot++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: dot == index ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: dot == index ? color : color.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
