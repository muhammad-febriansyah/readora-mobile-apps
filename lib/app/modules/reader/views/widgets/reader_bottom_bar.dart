import 'package:get/get.dart' show Obx, Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/readable_summary.dart';
import '../../../audio_player/views/widgets/mini_player.dart';
import '../../controllers/reader_controller.dart';

/// The chapter buttons, or the mini player once the audio was started.
class ReaderBottomBar extends StatelessWidget {
  const ReaderBottomBar({super.key, required this.controller, required this.summary});

  final ReaderController controller;
  final ReadableSummary summary;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final paper = controller.settings.paper.value;

      if (controller.isPlayingThis) {
        return MiniPlayerBar(
          playback: controller.playback,
          onOpen: controller.openPlayer,
          background: paper.background,
          foreground: paper.text,
          muted: paper.muted,
        );
      }

      return DecoratedBox(
        decoration: BoxDecoration(
          color: paper.background,
          boxShadow: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, -6), blurRadius: 20)],
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              spacing: 10,
              children: [
                _Square(
                  icon: Iconsax.arrow_left,
                  tooltip: 'Bab sebelumnya'.tr,
                  color: paper.text,
                  onTap: controller.chapterIndex.value == 0 ? null : controller.previous,
                ),
                Expanded(
                  child: AppButton(
                    label: switch (controller) {
                      _ when controller.isLockedHere => 'Lihat paket'.tr,
                      _ when controller.isLastChapter => 'Selesai'.tr,
                      _ => 'Bab berikutnya'.tr,
                    },
                    icon: switch (controller) {
                      _ when controller.isLockedHere => Iconsax.crown_1,
                      _ when controller.isLastChapter => Iconsax.tick_circle,
                      _ => Iconsax.arrow_right_1,
                    },
                    isExpanded: true,
                    onPressed: controller.next,
                  ),
                ),
                if (summary.audio != null)
                  _Square(icon: Iconsax.headphone, tooltip: 'Dengar'.tr, color: paper.text, onTap: controller.listen),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Square extends StatelessWidget {
  const _Square({required this.icon, required this.tooltip, required this.color, required this.onTap});

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          side: BorderSide(color: color.withValues(alpha: 0.2)),
        ),
        icon: Icon(icon, size: 20, color: color),
      ),
    );
  }
}
