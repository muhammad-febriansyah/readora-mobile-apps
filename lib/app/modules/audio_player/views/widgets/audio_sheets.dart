import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/playback_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/clock_text.dart';
import '../../../../core/utils/number_text.dart';
import '../../../../core/widgets/widgets.dart';

/// Speed and the sleep timer.
abstract final class AudioSettingsSheet {
  static String speedLabel(double speed) {
    final text = speed == speed.roundToDouble() ? '${speed.round()}' : NumberText.decimal(speed);

    return '${text}x';
  }

  static Future<void> show(PlaybackService playback) => AppSheet.show<void>(
    title: 'Pengaturan audio'.tr,
    builder: (context) {
      final label = Theme.of(context).textTheme.labelLarge;

      return Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kecepatan'.tr, style: label),
            const SizedBox(height: 8),
            Row(
              spacing: 8,
              children: [
                for (final speed in PlaybackService.speeds)
                  Expanded(
                    child: _Choice(
                      label: speedLabel(speed),
                      isSelected: playback.speed.value == speed,
                      onTap: () => playback.setSpeed(speed),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Timer tidur'.tr, style: label),
            const SizedBox(height: 8),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: _Choice(
                    label: 'Mati'.tr,
                    isSelected: playback.sleepChoice.value == null,
                    onTap: () => playback.setSleepTimer(null),
                  ),
                ),
                for (final minutes in PlaybackService.sleepMinutes)
                  Expanded(
                    child: _Choice(
                      label: '$minutes',
                      semanticLabel: '@minutes menit'.trParams({'minutes': '$minutes'}),
                      isSelected: playback.sleepChoice.value == minutes,
                      onTap: () => playback.setSleepTimer(minutes),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(left: 16, right: 8),
              decoration: BoxDecoration(color: AppColors.muted, borderRadius: AppRadius.lgAll),
              child: MergeSemantics(
                child: Row(
                  children: [
                    Expanded(child: Text('Berhenti di akhir bab'.tr, style: label)),
                    Switch(
                      value: playback.stopsAfterChapter.value,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) => playback.stopsAfterChapter.value = value,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(label: 'Tutup'.tr, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      );
    },
  );
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.isSelected, required this.onTap, this.semanticLabel});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.primary : AppColors.muted,
        borderRadius: AppRadius.mdAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? AppColors.onPrimary : AppColors.foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class AudioChaptersSheet {
  static Future<void> show(PlaybackService playback) => AppSheet.show<void>(
    title: 'Daftar bab'.tr,
    builder: (context) => Obx(() {
      final chapters = playback.summary.value?.chapters ?? const [];
      final current = playback.chapterIndex.value;

      return Column(
        children: [
          for (final (index, chapter) in chapters.indexed)
            _ChapterTile(
              number: index + 1,
              title: chapter.title,
              start: chapter.audioStart,
              isCurrent: index == current,
              isDone: index < current,
              onTap: () {
                playback.playChapter(index);
                Navigator.of(context).pop();
              },
            ),
        ],
      );
    }),
  );
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.number,
    required this.title,
    required this.start,
    required this.isCurrent,
    required this.isDone,
    required this.onTap,
  });

  final int number;
  final String title;
  final Duration? start;
  final bool isCurrent;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = isCurrent
        ? (AppColors.primary, AppColors.onPrimary)
        : isDone
        ? (AppColors.accent, AppColors.primary)
        : (AppColors.muted, AppColors.mutedForeground);

    return Semantics(
      button: true,
      selected: isCurrent,
      child: Material(
        color: isCurrent ? AppColors.accent : AppColors.card,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: start == null ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                  child: isCurrent
                      ? Icon(Iconsax.volume_high, size: 18, color: foreground)
                      : isDone
                      ? Icon(Iconsax.tick_circle, size: 18, color: foreground)
                      : Text(
                          '$number',
                          textScaler: TextScaler.noScaling,
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: foreground),
                        ),
                ),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                      color: isCurrent
                          ? AppColors.primary
                          : isDone
                          ? AppColors.mutedForeground
                          : AppColors.foreground,
                    ),
                  ),
                ),
                if (start case final start?)
                  Text(ClockText.of(start), style: GoogleFonts.poppins(fontSize: 13, color: AppColors.mutedForeground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
