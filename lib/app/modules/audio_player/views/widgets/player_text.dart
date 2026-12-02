import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/simple_html.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/readable_summary.dart';
import '../../../reader/views/widgets/reader_chapter.dart';
import '../../../reader/views/widgets/reader_settings_sheet.dart';
import '../../controllers/audio_player_controller.dart';
import '../audio_player_view.dart';
import 'playback_controls.dart';

/// The text of the chapter that plays, with the controls below it.
class PlayerText extends StatelessWidget {
  const PlayerText({super.key, required this.controller, required this.summary});

  final AudioPlayerController controller;
  final ReadableSummary summary;

  @override
  Widget build(BuildContext context) {
    final playback = controller.playback;
    final hasChapterTimes = summary.chapters.any((chapter) => (chapter.audioStart ?? Duration.zero) > Duration.zero);

    return PopScope(
      // Back leads to the cover first.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          controller.showsText.value = false;
        }
      },
      child: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, height: 320, child: AppGreenBackdrop()),
          Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: PlayerTopBar(
                  title: 'Baca sambil dengar'.tr,
                  onClose: () => controller.showsText.value = false,
                  trailing: AppRoundButton(
                    tooltip: 'Tampilan baca'.tr,
                    onTap: () => ReaderSettingsSheet.show(controller.settings),
                    child: Text(
                      'Aa',
                      textScaler: TextScaler.noScaling,
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Obx(
                  () => Row(
                    spacing: 14,
                    children: [
                      AppCover(
                        title: summary.book.title,
                        url: summary.book.coverUrl,
                        width: 44,
                        color: summary.color,
                        radius: AppRadius.sm,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              playback.chapter?.title ?? summary.book.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onPrimary,
                              ),
                            ),
                            Text(
                              'Bab @current dari @total'.trParams({
                                'current': '${playback.chapterIndex.value + 1}',
                                'total': '${summary.chaptersCount}',
                              }),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Obx(() {
                  final settings = controller.settings;
                  final chapter = summary.chapters[playback.chapterIndex.value];

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Material(
                      color: settings.paper.value.background,
                      borderRadius: AppRadius.heroAll,
                      clipBehavior: Clip.antiAlias,
                      child: SizedBox.expand(
                        child: SingleChildScrollView(
                          // Every chapter starts at its top.
                          key: ValueKey(chapter.id),
                          padding: const EdgeInsets.all(20),
                          child: HtmlBlocks(
                            blocks: SimpleHtml.parse(chapter.html),
                            style: settings.style,
                            boldOf: settings.bold,
                            accent: settings.paper.value.accent,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                  boxShadow: [BoxShadow(color: Color(0x1F000000), offset: Offset(0, -8), blurRadius: 24)],
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PlaybackSlider(controller: controller),
                        PlaybackControls(playback: playback, hasChapters: hasChapterTimes),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
