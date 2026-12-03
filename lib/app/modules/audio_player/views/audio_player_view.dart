import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/readable_summary.dart';
import '../controllers/audio_player_controller.dart';
import 'widgets/audio_sheets.dart';
import 'widgets/playback_controls.dart';
import 'widgets/player_text.dart';

class AudioPlayerView extends GetView<AudioPlayerController> {
  const AudioPlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Obx(() {
          final summary = controller.summary;
          final error = controller.loadError.value;

          if (summary != null && controller.showsText.value) {
            return PlayerText(controller: controller, summary: summary);
          }

          return _Player(controller: controller, summary: summary, error: error);
        }),
      ),
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({required this.controller, required this.summary, required this.error});

  final AudioPlayerController controller;
  final ReadableSummary? summary;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Small phones get a smaller cover, so every button stays in view.
    final coverWidth = (size.height * 0.25).clamp(120.0, 240.0);
    final overlap = coverWidth * 0.33;
    final statusBar = MediaQuery.paddingOf(context).top;
    final top = statusBar + 60 + 10;
    final summary = this.summary;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -400,
            left: 0,
            right: 0,
            height: 400 + top + coverWidth * 1.5 - 20,
            child: const AppGreenBackdrop(),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + coverWidth * 1.5 - overlap, 16, 0),
            child: Material(
              color: AppColors.card,
              borderRadius: AppRadius.heroAll,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, overlap + 22, 20, 18),
                child: summary == null
                    ? _Waiting(controller: controller, error: error)
                    : _Content(controller: controller, summary: summary),
              ),
            ),
          ),
          Positioned(
            top: top,
            left: 0,
            right: 0,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Color(0x80000000), offset: Offset(0, 24), blurRadius: 36, spreadRadius: -14),
                  ],
                ),
                child: AppCover(
                  title: summary?.book.title ?? '',
                  url: summary?.book.coverUrl,
                  width: coverWidth,
                  color: summary?.color ?? AppColors.primaryDark,
                  radius: 14,
                ),
              ),
            ),
          ),
          Positioned(
            top: statusBar,
            left: 16,
            right: 16,
            height: 60,
            child: PlayerTopBar(title: 'Sedang diputar'.tr, onClose: Get.back<void>),
          ),
        ],
      ),
    );
  }
}

/// The round button that closes, a title, and an optional button on the right.
class PlayerTopBar extends StatelessWidget {
  const PlayerTopBar({super.key, required this.title, required this.onClose, this.trailing});

  final String title;
  final VoidCallback onClose;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        AppRoundButton(
          tooltip: 'Tutup'.tr,
          onTap: onClose,
          child: const Icon(Iconsax.arrow_down_1, size: 20, color: AppColors.onPrimary),
        ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onPrimary),
          ),
        ),
        SizedBox(width: 44, child: trailing),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.controller, required this.summary});

  final AudioPlayerController controller;
  final ReadableSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final playback = controller.playback;
    final hasChapterTimes = summary.chapters.any((chapter) => (chapter.audioStart ?? Duration.zero) > Duration.zero);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(() {
          // Read every time, so the Obx always listens to something.
          final chapterIndex = playback.chapterIndex.value;

          return Semantics(
            liveRegion: true,
            child: Column(
              children: [
                if (hasChapterTimes)
                  Text(
                    'Bab @current dari @total'.trParams({
                      'current': '${chapterIndex + 1}',
                      'total': '${summary.chaptersCount}',
                    }),
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary),
                  ),
                const SizedBox(height: 2),
                Text(
                  hasChapterTimes ? playback.chapter?.title ?? summary.book.title : summary.book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (hasChapterTimes) summary.book.title,
                    if (summary.book.authors.isNotEmpty) summary.book.authorLine,
                  ].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        PlaybackSlider(controller: controller),
        const SizedBox(height: 10),
        PlaybackControls(playback: playback, hasChapters: hasChapterTimes),
        const SizedBox(height: 18),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _Action(
                  label: 'Kecepatan'.tr,
                  text: AudioSettingsSheet.speedLabel(playback.speed.value),
                  onTap: () => AudioSettingsSheet.show(playback),
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => _Action(
                  label: playback.sleepChoice.value == null
                      ? 'Timer'.tr
                      : '@minutes menit'.trParams({'minutes': '${playback.sleepChoice.value}'}),
                  icon: Iconsax.moon,
                  isActive: playback.sleepChoice.value != null || playback.stopsAfterChapter.value,
                  onTap: () => AudioSettingsSheet.show(playback),
                ),
              ),
            ),
            if (hasChapterTimes)
              Expanded(
                child: _Action(
                  label: 'Daftar bab'.tr,
                  icon: Iconsax.task_square,
                  onTap: () => AudioChaptersSheet.show(playback),
                ),
              ),
            Expanded(
              child: _Action(
                label: 'Teks'.tr,
                icon: Iconsax.document_text,
                onTap: () => controller.showsText.value = true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Dibacakan suara AI'.tr,
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap, this.icon, this.text, this.isActive = false});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final String? text;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.foreground;

    return Semantics(
      button: true,
      label: text == null ? label : '$label $text',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 3,
            children: [
              SizedBox(
                height: 26,
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: 21, color: color)
                      : Text(
                          text ?? '',
                          textScaler: TextScaler.noScaling,
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: color),
                        ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: GoogleFonts.poppins(fontSize: 11, color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.controller, required this.error});

  final AudioPlayerController controller;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final message = error;

    if (message == null) {
      return Semantics(
        label: 'Memuat audio'.tr,
        child: const Column(
          spacing: 14,
          children: [
            AppSkeleton(width: 90, height: 14),
            AppSkeleton(width: 220, height: 24),
            AppSkeleton(width: 150, height: 14),
            SizedBox(height: 4),
            AppSkeleton(width: double.infinity, height: 6),
            AppSkeleton(width: 72, height: 72, radius: 36),
          ],
        ),
      );
    }

    return Obx(
      () => AppEmptyState(
        icon: controller.isLocked.value ? Iconsax.lock_1 : Iconsax.headphone,
        title: controller.isLocked.value ? 'Audio khusus anggota'.tr : 'Audio gagal dimuat'.tr,
        description: message,
        action: controller.isLocked.value
            ? AppButton(label: 'Lihat paket'.tr, icon: Iconsax.crown_1, onPressed: controller.openPlans)
            : AppButton(label: 'Coba lagi'.tr, icon: Iconsax.refresh, onPressed: controller.load),
      ),
    );
  }
}
