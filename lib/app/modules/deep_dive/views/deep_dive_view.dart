import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/deep_dive.dart';
import '../../reader/views/widgets/reader_chapter.dart' show HtmlBlocks;
import '../../reader/views/widgets/reader_settings_sheet.dart';
import '../controllers/deep_dive_controller.dart';
import 'widgets/deep_dive_locked.dart';

class DeepDiveView extends GetView<DeepDiveController> {
  const DeepDiveView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final deepDive = controller.deepDive.value;
      final lock = controller.lock.value;
      final error = controller.error.value;

      if (lock != null) {
        return DeepDiveLocked(controller: controller, lock: lock);
      }

      if (deepDive == null || deepDive.sections.isEmpty) {
        return AppGreenPage(
          greenHeight: 130,
          header: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: AppPageBar(title: 'Deep Dive'.tr),
          ),
          children: [
            AppPageCard(
              minHeight: 320,
              child: switch ((deepDive, error)) {
                (_, final message?) => AppLoadError(message: message, onRetry: controller.load),
                (final _?, _) => AppEmptyState(icon: Iconsax.document_text, title: 'Deep Dive ini masih kosong'.tr),
                _ => const AppLoadingMore(),
              },
            ),
          ],
        );
      }

      return _Reading(controller: controller, deepDive: deepDive);
    });
  }
}

class _Reading extends StatelessWidget {
  const _Reading({required this.controller, required this.deepDive});

  final DeepDiveController controller;
  final DeepDive deepDive;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final sections = deepDive.sections;

    return Obx(() {
      final paper = settings.paper.value;
      final style = settings.style;
      final index = controller.index.value;
      final section = sections[index];
      final next = index + 1 < sections.length ? sections[index + 1] : null;

      return AppGreenPage(
        // A new section starts at its top.
        key: ValueKey(index),
        greenHeight: 290,
        header: _Header(controller: controller, deepDive: deepDive),
        bottomBar: AppBottomBar(
          child: Row(
            spacing: 10,
            children: [
              if (index > 0)
                AppRoundButton(
                  tooltip: 'Bagian sebelumnya'.tr,
                  background: AppColors.mutedSurface,
                  onTap: controller.previous,
                  child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.foreground),
                ),
              Expanded(
                child: AppButton(
                  label: next == null ? 'Selesai'.tr : 'Lanjut: @title'.trParams({'title': next.title}),
                  icon: next == null ? Iconsax.tick_circle : null,
                  size: AppButtonSize.lg,
                  isExpanded: true,
                  onPressed: controller.next,
                ),
              ),
            ],
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              decoration: BoxDecoration(color: paper.background, borderRadius: BorderRadius.circular(28)),
              child: SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Bagian @current dari @total'.trParams({
                        'current': '${index + 1}',
                        'total': '${sections.length}',
                      }),
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: paper.accent),
                    ),
                    const SizedBox(height: 4),
                    Semantics(
                      header: true,
                      child: Text(
                        section.title,
                        style: settings.bold(
                          style.copyWith(fontSize: settings.size.value + 7, height: 1.25, letterSpacing: -0.3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    HtmlBlocks(blocks: section.blocks, style: style, boldOf: settings.bold, accent: paper.accent),
                    const SizedBox(height: 4),
                    SelectionContainer.disabled(
                      child: Row(
                        spacing: 6,
                        children: [
                          Icon(Iconsax.magic_star, size: 15, color: paper.muted),
                          Expanded(
                            child: Text(
                              'Ditulis AI, diterbitkan Readora'.tr,
                              style: GoogleFonts.poppins(fontSize: 12, color: paper.muted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller, required this.deepDive});

  final DeepDiveController controller;
  final DeepDive deepDive;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final white = AppColors.onPrimary;
    final book = controller.book;
    final sections = deepDive.sections;
    final selected = controller.index.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageBar(
          title: '',
          action: AppRoundButton(
            tooltip: 'Tampilan baca'.tr,
            onTap: () => ReaderSettingsSheet.show(controller.settings),
            child: Text(
              'Aa',
              textScaler: TextScaler.noScaling,
              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: white),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            spacing: 14,
            children: [
              if (book != null) AppCover(title: book.title, url: book.coverUrl, width: 48, radius: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book?.title ?? 'Deep Dive'.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge?.copyWith(color: white),
                    ),
                    Text(
                      'Deep Dive, @count bagian'.trParams({'count': '${sections.length}'}),
                      style: text.bodySmall?.copyWith(color: white.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '@minutes menit'.trParams({'minutes': '${deepDive.minutes}'}),
                  style: text.labelMedium?.copyWith(color: white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          // The page rebuilds for every section, so the strip reads the index directly.
          child: ListView.separated(
            // Keeps its place when the page is rebuilt for another section.
            key: const PageStorageKey('deep-dive-sections'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: sections.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, position) {
              final isSelected = position == selected;

              return Semantics(
                button: true,
                selected: isSelected,
                child: Material(
                  color: isSelected ? AppColors.card : white.withValues(alpha: 0.14),
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => controller.show(position),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            sections[position].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isSelected ? AppColors.primary : white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
