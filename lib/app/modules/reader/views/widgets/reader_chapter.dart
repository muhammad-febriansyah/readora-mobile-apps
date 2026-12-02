import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:get/get.dart' show Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/simple_html.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/readable_summary.dart';
import '../../controllers/reader_controller.dart';
import 'reader_marked_text.dart';

/// The text of one chapter. Each chapter starts at its top.
class ReaderChapterText extends StatefulWidget {
  const ReaderChapterText({
    super.key,
    required this.controller,
    required this.summary,
    required this.index,
    required this.onFold,
  });

  final ReaderController controller;
  final ReadableSummary summary;
  final int index;

  /// True while the header should make room for the text.
  final ValueChanged<bool> onFold;

  @override
  State<ReaderChapterText> createState() => _ReaderChapterTextState();
}

class _ReaderChapterTextState extends State<ReaderChapterText> {
  late final SummaryChapter _chapter = widget.summary.chapters[widget.index];

  ReaderController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onFold(false));
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    final metrics = notification.metrics;

    if (notification is ScrollUpdateNotification) {
      _controller.onScroll(metrics.maxScrollExtent <= 0 ? 1 : metrics.pixels / metrics.maxScrollExtent);
    }

    if (notification is UserScrollNotification) {
      // Short chapters never fold, or the text would jump under the finger.
      if (notification.direction == ScrollDirection.reverse && metrics.maxScrollExtent > 320) {
        widget.onFold(true);
      } else if (notification.direction == ScrollDirection.forward) {
        widget.onFold(false);
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Obx(() {
        final settings = _controller.settings;
        final paper = settings.paper.value;
        final style = settings.style;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ChapterLine(controller: _controller, summary: widget.summary, index: widget.index, chapter: _chapter),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: Text(
                  _chapter.title,
                  style: settings.bold(
                    style.copyWith(fontSize: settings.size.value + 8, height: 1.25, letterSpacing: -0.3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ReaderMarkedText(
                controller: _controller,
                chapter: _chapter,
                style: style,
                boldOf: settings.bold,
                accent: paper.accent,
                isDark: paper.isDark,
              ),
              if (_isLast && widget.summary.lockedChapters > 0) ...[
                const SizedBox(height: 12),
                _LockedCard(count: widget.summary.lockedChapters, onTap: _controller.openPlans),
              ] else if (_controller.isPlayingThis) ...[
                // The mini player takes the place of the buttons below.
                const SizedBox(height: 4),
                AppButton(
                  label: _isLast ? 'Selesai'.tr : 'Bab berikutnya'.tr,
                  icon: _isLast ? Iconsax.tick_circle : Iconsax.arrow_right_1,
                  variant: AppButtonVariant.outline,
                  onPressed: _controller.next,
                ),
              ],
              // The text behind the panel can still be scrolled into view.
              Obx(() => SizedBox(height: _controller.highlights.hasPanel ? 230 : 0)),
            ],
          ),
        );
      }),
    );
  }

  bool get _isLast => widget.index == widget.summary.chapters.length - 1;
}

/// Chapter number on the left, reading time or audio on the right.
class _ChapterLine extends StatelessWidget {
  const _ChapterLine({required this.controller, required this.summary, required this.index, required this.chapter});

  final ReaderController controller;
  final ReadableSummary summary;
  final int index;
  final SummaryChapter chapter;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final paper = controller.settings.paper.value;
      final isHere = controller.isPlayingThis && controller.playback.isPlaying.value && !controller.isAudioElsewhere;

      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                'Bab @current dari @total'.trParams({'current': '${index + 1}', 'total': '${summary.chaptersCount}'}),
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: paper.accent),
              ),
            ),
            if (controller.isPlayingThis && controller.isAudioElsewhere)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.55),
                child: _Pill(
                  icon: Iconsax.volume_high,
                  label: 'Ke bab yang diputar'.tr,
                  color: paper.accent,
                  onTap: controller.goToAudio,
                ),
              )
            else if (isHere)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.55),
                child: _Pill(icon: Iconsax.volume_high, label: 'Sedang diputar'.tr, color: paper.accent),
              )
            else
              Text(
                '@minutes menit'.trParams({'minutes': '${summary.minutesOf(chapter)}'}),
                style: GoogleFonts.poppins(fontSize: 12, color: paper.muted),
              ),
          ],
        ),
      );
    });
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color, this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: AppRadius.fullAll),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(icon, size: 14, color: color),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text from the admin editor in the style the reader chose.
class HtmlBlocks extends StatelessWidget {
  const HtmlBlocks({
    super.key,
    required this.blocks,
    required this.style,
    required this.boldOf,
    required this.accent,
    this.spanOf,
    this.wrap,
  });

  final List<HtmlBlock> blocks;
  final TextStyle style;
  final TextStyle Function(TextStyle style) boldOf;
  final Color accent;

  /// Builds the text of a block, for example to mark parts of it.
  final TextSpan Function(int index, TextStyle base)? spanOf;

  /// Something around the text of a block.
  final Widget Function(int index, Widget text)? wrap;

  Widget _text(int index, TextStyle base) {
    final text = Text.rich(spanOf?.call(index, base) ?? spanFor(blocks[index], base, boldOf));

    return wrap?.call(index, text) ?? text;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in blocks.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: block.type == HtmlBlockType.heading ? 8 : 16),
            child: switch (block.type) {
              HtmlBlockType.divider => Divider(height: 1, color: style.color?.withValues(alpha: 0.2)),
              HtmlBlockType.heading => _text(
                index,
                boldOf(style.copyWith(fontSize: (style.fontSize ?? 17) + 3, height: 1.35)),
              ),
              HtmlBlockType.quote => Container(
                padding: const EdgeInsets.only(left: 16),
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: accent, width: 3)),
                ),
                child: _text(index, style.copyWith(fontStyle: FontStyle.italic)),
              ),
              HtmlBlockType.bullet => _item(index, '•'),
              HtmlBlockType.numbered => _item(index, '${block.number}.'),
              HtmlBlockType.paragraph => _text(index, style),
            },
          ),
      ],
    );
  }

  Widget _item(int index, String marker) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The marker is not part of the text, so it cannot be selected.
        SelectionContainer.disabled(
          child: SizedBox(
            width: 26,
            child: Text(marker, style: boldOf(style.copyWith(color: accent))),
          ),
        ),
        Expanded(child: _text(index, style)),
      ],
    );
  }

  static TextSpan spanFor(HtmlBlock block, TextStyle base, TextStyle Function(TextStyle style) boldOf) => TextSpan(
    style: base,
    children: [for (final run in block.runs) TextSpan(text: run.text, style: styleOf(run, base, boldOf))],
  );

  static TextStyle? styleOf(HtmlRun run, TextStyle base, TextStyle Function(TextStyle style) boldOf) =>
      switch ((run.isBold, run.isItalic)) {
        (true, true) => boldOf(base).copyWith(fontStyle: FontStyle.italic),
        (true, false) => boldOf(base),
        (false, true) => base.copyWith(fontStyle: FontStyle.italic),
        _ => null,
      };
}

class _LockedCard extends StatelessWidget {
  const _LockedCard({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: AppRadius.heroAll,
      child: Stack(
        children: [
          const Positioned.fill(child: AppGreenBackdrop()),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(color: AppColors.onPrimary.withValues(alpha: 0.14), shape: BoxShape.circle),
                  child: const Icon(Iconsax.lock_1, size: 26, color: AppColors.onPrimary),
                ),
                const SizedBox(height: 12),
                Text(
                  'Masih ada @count bab lagi'.trParams({'count': '$count'}),
                  textAlign: TextAlign.center,
                  style: text.titleLarge?.copyWith(color: AppColors.onPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Berlangganan untuk membaca sampai selesai, mendengar audionya, dan bertanya ke Libbi.'.tr,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Lihat paket'.tr,
                  icon: Iconsax.crown_1,
                  variant: AppButtonVariant.outline,
                  isExpanded: true,
                  onPressed: onTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReaderSkeleton extends StatelessWidget {
  const ReaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat ringkasan'.tr,
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            AppSkeleton(width: 110, height: 14),
            AppSkeleton(width: 240, height: 28),
            SizedBox(height: 4),
            AppSkeleton(width: double.infinity),
            AppSkeleton(width: double.infinity),
            AppSkeleton(width: double.infinity),
            AppSkeleton(width: 200),
            SizedBox(height: 4),
            AppSkeleton(width: double.infinity),
            AppSkeleton(width: double.infinity),
            AppSkeleton(width: 260),
          ],
        ),
      ),
    );
  }
}
