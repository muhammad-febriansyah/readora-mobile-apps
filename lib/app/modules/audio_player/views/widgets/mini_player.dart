import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/playback_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/utils/clock_text.dart';
import '../../../../core/widgets/widgets.dart';

/// Under the text of the reader, in the colors of its paper.
class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({
    super.key,
    required this.playback,
    required this.onOpen,
    this.background = AppColors.card,
    this.foreground = AppColors.foreground,
    this.muted = AppColors.mutedForeground,
  });

  final PlaybackService playback;
  final VoidCallback onOpen;
  final Color background;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, -6), blurRadius: 20)],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlaybackLine(playback: playback),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: _Title(playback: playback, onOpen: onOpen, foreground: foreground, muted: muted),
                  ),
                  AppRoundButton(
                    tooltip: 'Mundur 15 detik'.tr,
                    background: foreground.withValues(alpha: 0.07),
                    onTap: playback.backward,
                    child: Icon(Iconsax.backward_15_seconds, size: 20, color: foreground),
                  ),
                  PlayButton(playback: playback, size: 50),
                  AppRoundButton(
                    tooltip: 'Buka pemutar'.tr,
                    background: foreground.withValues(alpha: 0.07),
                    onTap: onOpen,
                    child: Icon(Iconsax.arrow_up_2, size: 20, color: foreground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Over the tab bar while the reader looks around. Can be closed.
class MiniPlayerPill extends StatelessWidget {
  const MiniPlayerPill({super.key, required this.playback, required this.onOpen});

  final PlaybackService playback;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: AppRadius.lgAll, boxShadow: AppShadows.floating),
      child: Material(
        color: AppColors.card,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
              child: Row(
                spacing: 4,
                children: [
                  Expanded(
                    child: _Title(
                      playback: playback,
                      onOpen: onOpen,
                      foreground: AppColors.foreground,
                      muted: AppColors.mutedForeground,
                    ),
                  ),
                  PlayButton(playback: playback, size: 44),
                  IconButton(
                    onPressed: playback.close,
                    tooltip: 'Tutup pemutar'.tr,
                    iconSize: 20,
                    color: AppColors.mutedForeground,
                    icon: const Icon(Iconsax.close_circle),
                  ),
                ],
              ),
            ),
            PlaybackLine(playback: playback),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.playback, required this.onOpen, required this.foreground, required this.muted});

  final PlaybackService playback;
  final VoidCallback onOpen;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      hint: 'Buka pemutar'.tr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Obx(() {
          final summary = playback.summary.value;

          if (summary == null) {
            return const SizedBox.shrink();
          }

          return Row(
            spacing: 12,
            children: [
              AppCover(
                title: summary.book.title,
                url: summary.book.coverUrl,
                width: 36,
                color: summary.color,
                radius: 6,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playback.chapter?.title ?? summary.book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
                    ),
                    ExcludeSemantics(
                      child: Text(
                        '@position dari @total'.trParams({
                          'position': ClockText.of(playback.position.value),
                          'total': ClockText.of(playback.duration.value),
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 12, height: 1.4, color: muted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// How far the audio is, without a handle.
class PlaybackLine extends StatelessWidget {
  const PlaybackLine({super.key, required this.playback});

  final PlaybackService playback;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Obx(() {
        final total = playback.duration.value.inMilliseconds;

        return LinearProgressIndicator(
          value: total == 0 ? 0 : (playback.position.value.inMilliseconds / total).clamp(0.0, 1.0),
          minHeight: 3,
          color: AppColors.primary,
          backgroundColor: AppColors.accent,
        );
      }),
    );
  }
}

/// Play or pause. Shows a spinner while the network is slow.
class PlayButton extends StatelessWidget {
  const PlayButton({super.key, required this.playback, required this.size});

  final PlaybackService playback;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isPlaying = playback.isPlaying.value;
      final label = isPlaying ? 'Jeda'.tr : 'Putar'.tr;

      return Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          onTap: playback.toggle,
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: playback.toggle,
              child: SizedBox.square(
                dimension: size,
                child: Center(
                  child: playback.isLoading.value
                      ? SizedBox.square(
                          dimension: size * 0.4,
                          child: const CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onPrimary),
                        )
                      : Icon(
                          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: size * 0.56,
                          color: AppColors.onPrimary,
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
