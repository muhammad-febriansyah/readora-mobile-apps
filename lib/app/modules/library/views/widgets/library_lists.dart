import 'package:get/get.dart' show Get, GetNavigation, Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/reading_list.dart';
import '../../../../routes/app_links.dart';
import '../../controllers/reading_lists_controller.dart';
import 'list_forms.dart';

/// Playlists as stacks of covers, and the reading plans below.
class LibraryLists extends StatelessWidget {
  const LibraryLists({super.key, required this.controller});

  final ReadingListsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final playlists = controller.playlists.value;
      final plans = controller.plans.value;
      final error = controller.error.value;

      if (playlists == null || plans == null) {
        return AppPageCard(
          minHeight: 320,
          child: error == null ? const _Skeleton() : AppLoadError(message: error, onRetry: controller.load),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageCard(
            child: playlists.isEmpty
                ? AppEmptyState(
                    icon: Iconsax.music_playlist,
                    title: 'Belum ada playlist'.tr,
                    description: 'Kumpulkan buku yang ingin dibaca berurutan.'.tr,
                    action: AppButton(
                      label: 'Buat playlist'.tr,
                      icon: Iconsax.add,
                      onPressed: () => ListForms.createPlaylist(controller),
                    ),
                  )
                : _Grid(playlists: playlists),
          ),
          AppPageCard(
            top: 12,
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: AppSectionTitle(
                    title: 'Rencana baca'.tr,
                    action: 'Buat rencana'.tr,
                    onAction: () => PlanForm.show(controller),
                  ),
                ),
                if (plans.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    child: Text(
                      'Susun beberapa buku dengan target selesai.'.tr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                    ),
                  ),
                for (final plan in plans) _PlanTile(plan: plan),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.playlists});

  final List<Playlist> playlists;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 190).floor().clamp(2, 4);
        final width = ((constraints.maxWidth - 14 * (columns - 1)) / columns).floorToDouble();

        return Wrap(
          spacing: 14,
          runSpacing: 18,
          children: [
            for (final playlist in playlists)
              SizedBox(
                width: width,
                child: _Stack(playlist: playlist, width: width),
              ),
          ],
        );
      },
    );
  }
}

/// The first covers of a playlist, one behind the other.
class _Stack extends StatelessWidget {
  const _Stack({required this.playlist, required this.width});

  final Playlist playlist;
  final double width;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final books = playlist.books.take(3).toList();
    final cover = width * 0.42;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Get.toNamed<void>(AppLinks.playlistDetail(playlist.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ColoredBox(
                  color: AppColors.heat.first,
                  child: SizedBox(
                    width: width,
                    height: width * 0.78,
                    child: books.isEmpty
                        ? const Icon(Iconsax.music_playlist, size: 34, color: AppColors.mutedForeground)
                        : Stack(
                            clipBehavior: Clip.hardEdge,
                            children: [
                              for (var index = books.length - 1; index >= 0; index--)
                                Positioned(
                                  left: width * (0.12 + index * 0.19),
                                  top: 16 + index * 4,
                                  child: Transform.rotate(
                                    angle: (index - 1) * 0.087,
                                    child: DecoratedBox(
                                      decoration: const BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0x66000000),
                                            offset: Offset(0, 10),
                                            blurRadius: 16,
                                            spreadRadius: -8,
                                          ),
                                        ],
                                      ),
                                      child: AppCover(
                                        title: books[index].title,
                                        url: books[index].coverUrl,
                                        width: cover,
                                        radius: 7,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
              Text(
                '@count buku'.trParams({'count': '${playlist.books.length}'}),
                style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan});

  final ReadingPlan plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final target = plan.targetDate;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => Get.toNamed<void>(AppLinks.readingPlanDetail(plan.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              spacing: 14,
              children: [
                PlanRing(percent: plan.percent),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                      Text(
                        [
                          '@count dari @total buku'.trParams({
                            'count': '${plan.completedCount}',
                            'total': '${plan.books.length}',
                          }),
                          if (target != null) 'target @date'.trParams({'date': DateText.dayMonth(target)}),
                        ].join(', '),
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
                const Icon(Iconsax.arrow_right_3, size: 16, color: AppColors.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How much of a plan is done.
class PlanRing extends StatelessWidget {
  const PlanRing({super.key, required this.percent, this.size = 46});

  final int percent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(2),
            child: SizedBox.expand(
              child: ExcludeSemantics(
                child: CircularProgressIndicator(
                  value: percent / 100,
                  strokeWidth: 5,
                  strokeCap: StrokeCap.round,
                  color: AppColors.primary,
                  backgroundColor: AppColors.mutedSurface,
                ),
              ),
            ),
          ),
          Text(
            '$percent%',
            textScaler: TextScaler.noScaling,
            style: GoogleFonts.poppins(fontSize: size * 0.24, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat koleksi'.tr,
      child: const Row(
        spacing: 14,
        children: [
          Expanded(child: AppSkeleton(height: 122, radius: 18)),
          Expanded(child: AppSkeleton(height: 122, radius: 18)),
        ],
      ),
    );
  }
}
