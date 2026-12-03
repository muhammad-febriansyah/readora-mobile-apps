import 'package:get/get.dart' show Get, GetNavigation, Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/readable_summary.dart';
import '../../controllers/reader_controller.dart';
import 'reader_settings_sheet.dart';

class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({super.key, required this.controller});

  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        spacing: 4,
        children: [
          AppRoundButton(
            tooltip: 'Kembali'.tr,
            onTap: Get.back<void>,
            child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.onPrimary),
          ),
          const Spacer(),
          Obx(() {
            // Nothing can be loved or saved before the book is known.
            if (controller.summary.value == null) {
              return const SizedBox.shrink();
            }

            final isLiked = controller.isLiked.value;
            final isMarking = controller.highlights.isMarking.value;

            return Row(
              spacing: 4,
              children: [
                AppRoundButton(
                  tooltip: isMarking ? 'Matikan stabilo'.tr : 'Stabilo'.tr,
                  background: isMarking ? AppColors.card : null,
                  onTap: controller.highlights.toggleMarking,
                  child: Icon(Iconsax.brush_1, size: 20, color: isMarking ? AppColors.primary : AppColors.onPrimary),
                ),
                AppRoundButton(
                  tooltip: 'Diskusi dengan Libbi'.tr,
                  onTap: controller.openRoom,
                  child: const Icon(Iconsax.magic_star, size: 20, color: AppColors.onPrimary),
                ),
                AppRoundButton(
                  tooltip: isLiked ? 'Batal suka'.tr : 'Suka buku ini'.tr,
                  onTap: controller.toggleLiked,
                  child: AppHeart(isFilled: isLiked, color: isLiked ? const Color(0xFFFDA4B4) : AppColors.onPrimary),
                ),
              ],
            );
          }),
          AppRoundButton(
            tooltip: 'Tampilan baca'.tr,
            onTap: () => ReaderSettingsSheet.show(controller.settings, reader: controller),
            child: Text(
              'Aa',
              textScaler: TextScaler.noScaling,
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cover, title, author, and how much was read.
class ReaderLabel extends StatelessWidget {
  const ReaderLabel({super.key, required this.controller, required this.summary});

  final ReaderController controller;
  final ReadableSummary summary;

  @override
  Widget build(BuildContext context) {
    final soft = AppColors.onPrimary.withValues(alpha: 0.8);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
      child: Row(
        spacing: 14,
        children: [
          AppCover(
            title: summary.book.title,
            url: summary.book.coverUrl,
            width: 46,
            color: summary.color,
            radius: AppRadius.sm,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  [
                    if (summary.book.authors.isNotEmpty) summary.book.authorLine,
                    '@count bab'.trParams({'count': '${summary.chaptersCount}'}),
                  ].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 12.5, height: 1.4, color: soft),
                ),
              ],
            ),
          ),
          Obx(() => ReaderRing(percent: controller.percent)),
        ],
      ),
    );
  }
}

class ReaderRing extends StatelessWidget {
  const ReaderRing({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '@percent persen dibaca'.trParams({'percent': '$percent'}),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 46,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder(
              tween: Tween<double>(end: percent / 100),
              duration: const Duration(milliseconds: 250),
              builder: (context, value, _) => SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    color: AppColors.onPrimary,
                    backgroundColor: AppColors.onPrimary.withValues(alpha: 0.18),
                  ),
                ),
              ),
            ),
            Text(
              '$percent%',
              textScaler: TextScaler.noScaling,
              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.onPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

/// One label for each chapter, also for the locked ones.
class ReaderChapterChips extends StatefulWidget {
  const ReaderChapterChips({super.key, required this.controller, required this.summary});

  final ReaderController controller;
  final ReadableSummary summary;

  @override
  State<ReaderChapterChips> createState() => _ReaderChapterChipsState();
}

class _ReaderChapterChipsState extends State<ReaderChapterChips> {
  final _keys = <int, GlobalKey>{};
  final _scroll = ScrollController();
  int? _shown;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the chapter to the middle of the row.
  void _reveal(int index) {
    if (_shown == index) {
      return;
    }

    final isFirst = _shown == null;
    _shown = index;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _keys[index]?.currentContext;

      if (mounted && chip != null && chip.mounted && _scroll.hasClients) {
        final box = chip.findRenderObject()! as RenderBox;
        final row = context.findRenderObject()! as RenderBox;
        final middle = box.localToGlobal(Offset(box.size.width / 2, 0), ancestor: row).dx;
        final target = (_scroll.offset + middle - row.size.width / 2).clamp(0.0, _scroll.position.maxScrollExtent);

        if (isFirst || MediaQuery.disableAnimationsOf(context)) {
          _scroll.jumpTo(target);
        } else {
          _scroll.animateTo(target, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: SizedBox(
          height: 40,
          child: Obx(() {
            final current = widget.controller.chapterIndex.value;
            _reveal(current);

            return SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  for (final (index, chapter) in summary.chapters.indexed)
                    _Chip(
                      key: _keys.putIfAbsent(index, GlobalKey.new),
                      label: chapter.title,
                      number: index + 1,
                      isCurrent: index == current,
                      isDone: index < current,
                      onTap: () => widget.controller.showChapter(index),
                    ),
                  for (var index = summary.chapters.length; index < summary.chaptersCount; index++)
                    _Chip(
                      label: 'Bab @number'.trParams({'number': '${index + 1}'}),
                      number: index + 1,
                      isLocked: true,
                      onTap: () => widget.controller.showChapter(index),
                    ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.number,
    required this.onTap,
    this.isCurrent = false,
    this.isDone = false,
    this.isLocked = false,
  });

  final String label;
  final int number;
  final VoidCallback onTap;
  final bool isCurrent;
  final bool isDone;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final foreground = isCurrent ? AppColors.primary : AppColors.onPrimary;
    final dot = isCurrent ? AppColors.primary : AppColors.onPrimary.withValues(alpha: 0.2);

    return Semantics(
      button: true,
      selected: isCurrent,
      label: isLocked ? '$label, ${'terkunci'.tr}' : '${'Bab @number'.trParams({'number': '$number'})}, $label',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isCurrent ? AppColors.card : AppColors.onPrimary.withValues(alpha: 0.14),
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 14, 0),
            child: Row(
              spacing: 8,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                  child: isLocked
                      ? const Icon(Iconsax.lock_1, size: 13, color: AppColors.onPrimary)
                      : isDone
                      ? const Icon(Iconsax.tick_circle, size: 15, color: AppColors.onPrimary)
                      : Text(
                          '$number',
                          textScaler: TextScaler.noScaling,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onPrimary,
                          ),
                        ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 190),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
