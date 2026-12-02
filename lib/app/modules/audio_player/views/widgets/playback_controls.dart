import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/playback_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/clock_text.dart';
import '../../controllers/audio_player_controller.dart';
import 'mini_player.dart';

/// The time line with a handle. The audio only jumps when the handle is let go.
class PlaybackSlider extends StatelessWidget {
  const PlaybackSlider({super.key, required this.controller});

  final AudioPlayerController controller;

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.poppins(fontSize: 12, color: AppColors.mutedForeground);

    return Obx(() {
      final playback = controller.playback;
      final total = playback.duration.value;
      final current = controller.dragged.value ?? playback.position.value;
      final max = total.inMilliseconds.toDouble();

      return Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 5,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.mutedSurface,
              thumbColor: AppColors.primary,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              trackShape: const _FullWidthTrack(),
            ),
            child: Slider(
              value: current.inMilliseconds.toDouble().clamp(0, max),
              max: max <= 0 ? 1 : max,
              semanticFormatterCallback: (value) => '@position dari @total'.trParams({
                'position': ClockText.of(Duration(milliseconds: value.round())),
                'total': ClockText.of(total),
              }),
              onChanged: max <= 0 ? null : (value) => controller.dragged.value = Duration(milliseconds: value.round()),
              onChangeEnd: (value) async {
                await playback.seek(Duration(milliseconds: value.round()));
                controller.dragged.value = null;
              },
            ),
          ),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ClockText.of(current), style: style),
                Text(ClockText.of(total), style: style),
              ],
            ),
          ),
        ],
      );
    });
  }
}

/// Starts and ends with the text below it instead of leaving room for the handle.
class _FullWidthTrack extends RoundedRectSliderTrackShape {
  const _FullWidthTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight ?? 4;

    return Rect.fromLTWH(offset.dx, offset.dy + (parentBox.size.height - height) / 2, parentBox.size.width, height);
  }
}

class PlaybackControls extends StatelessWidget {
  const PlaybackControls({super.key, required this.playback, required this.hasChapters});

  final PlaybackService playback;
  final bool hasChapters;

  /// Four 48 dp controls and the 70 dp play button, or two controls without chapters.
  double get _neededWidth => (hasChapters ? 4 : 2) * 48 + 70 + (hasChapters ? 24 : 12);

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (hasChapters) _Control(Iconsax.previous, 'Bab sebelumnya'.tr, playback.previousChapter, 26),
        _Control(Iconsax.backward_15_seconds, 'Mundur 15 detik'.tr, playback.backward, 30),
        PlayButton(playback: playback, size: 70),
        _Control(Iconsax.forward_15_seconds, 'Maju 15 detik'.tr, playback.forward, 30),
        if (hasChapters) _Control(Iconsax.next, 'Bab berikutnya'.tr, playback.nextChapter, 26),
      ],
    );

    // A narrow phone shrinks the whole row a little instead of cutting it off.
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= _neededWidth
          ? row
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(width: _neededWidth, child: row),
            ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control(this.icon, this.tooltip, this.onTap, this.size);

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      padding: EdgeInsets.zero,
      icon: Icon(icon, size: size, color: AppColors.foreground),
    );
  }
}
