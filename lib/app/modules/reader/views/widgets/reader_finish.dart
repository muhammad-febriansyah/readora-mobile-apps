import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' show Get, GetNavigation, Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/simple_html.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_detail.dart';
import '../../../../data/models/readable_summary.dart';
import '../../controllers/reader_controller.dart';
import 'reader_report_sheet.dart';

/// What stays after the last chapter: the key points, a question, and what to
/// read next.
class ReaderFinish extends StatelessWidget {
  const ReaderFinish({super.key, required this.controller, required this.summary});

  static const _overscroll = 400.0;

  final ReaderController controller;
  final ReadableSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reflection = summary.reflectionHtml;
    final statusBar = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -_overscroll,
                      left: 0,
                      right: 0,
                      // Taller with large text, so the white title never lands on the light background.
                      height: _overscroll + statusBar + 270 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
                      child: const AppGreenBackdrop(),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, statusBar + 6, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              AppRoundButton(
                                tooltip: 'Kembali'.tr,
                                onTap: Get.back<void>,
                                child: const Icon(Iconsax.arrow_left_2, size: 20, color: AppColors.onPrimary),
                              ),
                              const Spacer(),
                              AppRoundButton(
                                tooltip: 'Laporkan ringkasan'.tr,
                                onTap: () => ReaderReportSheet.show(controller),
                                child: const Icon(Iconsax.flag, size: 20, color: AppColors.onPrimary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 62,
                            height: 62,
                            decoration: const BoxDecoration(color: AppColors.card, shape: BoxShape.circle),
                            child: const Icon(Iconsax.tick_circle, size: 34, color: AppColors.primary),
                          ),
                          const SizedBox(height: 10),
                          Semantics(
                            header: true,
                            liveRegion: true,
                            child: Text(
                              'Selesai dibaca'.tr,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${summary.book.title}, ${'@minutes menit'.trParams({'minutes': '${summary.minutes}'})}',
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(color: AppColors.onPrimary.withValues(alpha: 0.85)),
                          ),
                          const SizedBox(height: 18),
                          if (summary.keyPoints.isNotEmpty) _KeyPoints(points: summary.keyPoints),
                          if (reflection != null) ...[
                            const SizedBox(height: 12),
                            _Reflection(text: SimpleHtml.toText(reflection)),
                          ],
                          if (summary.keyPoints.isEmpty && reflection == null)
                            AppCard(
                              child: Text(
                                'Bagus! Bacaan ini sudah tercatat di aktivitasmu.'.tr,
                                textAlign: TextAlign.center,
                                style: text.bodyMedium,
                              ),
                            ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Diskusi dengan Libbi'.tr,
                            icon: Iconsax.magic_star,
                            variant: AppButtonVariant.outline,
                            onPressed: controller.openRoom,
                          ),
                          const SizedBox(height: 8),
                          AppButton(
                            label: 'Baca lagi'.tr,
                            icon: Iconsax.refresh,
                            variant: AppButtonVariant.ghost,
                            onPressed: controller.readAgain,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Next(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _KeyPoints extends StatelessWidget {
  const _KeyPoints({required this.points});

  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Material(
      color: AppColors.card,
      borderRadius: AppRadius.heroAll,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text('Poin kunci'.tr, style: text.titleMedium),
            for (final point in points)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Iconsax.tick_circle, size: 20, color: AppColors.primary),
                  ),
                  Expanded(
                    child: HtmlInline(html: point, style: text.bodyMedium!.copyWith(height: 1.5)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One line of HTML with its bold and italic words.
class HtmlInline extends StatelessWidget {
  const HtmlInline({super.key, required this.html, required this.style});

  final String html;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final block in SimpleHtml.parse(html))
            for (final run in block.runs)
              TextSpan(
                text: run.text,
                style: run.isBold
                    ? GoogleFonts.poppins(textStyle: style, fontWeight: FontWeight.w600)
                    : run.isItalic
                    ? style.copyWith(fontStyle: FontStyle.italic)
                    : null,
              ),
        ],
      ),
    );
  }
}

class _Reflection extends StatelessWidget {
  const _Reflection({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppRadius.lgAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text('Refleksi'.tr, style: theme.titleSmall?.copyWith(color: AppColors.onAccent)),
          Text(text, style: theme.bodyMedium?.copyWith(height: 1.55)),
        ],
      ),
    );
  }
}

class _Next extends StatelessWidget {
  const _Next({required this.controller});

  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final related = controller.related;
      final isLiked = controller.isLiked.value;

      return DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.card,
          boxShadow: [BoxShadow(color: Color(0x14000000), offset: Offset(0, -6), blurRadius: 20)],
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (related.isNotEmpty)
                  Row(
                    spacing: 12,
                    children: [
                      AppCover(
                        title: related.first.title,
                        url: related.first.coverUrl,
                        width: 40,
                        radius: AppRadius.sm,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Berikutnya untukmu'.tr,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground),
                            ),
                            Text(
                              related.first.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                Row(
                  spacing: 10,
                  children: [
                    AppRoundButton(
                      tooltip: isLiked ? 'Batal suka'.tr : 'Suka buku ini'.tr,
                      background: AppColors.loveSurface,
                      onTap: controller.toggleLiked,
                      child: AppHeart(isFilled: isLiked),
                    ),
                    AppRoundButton(
                      tooltip: 'Komentar'.tr,
                      background: AppColors.muted,
                      onTap: controller.openComments,
                      child: const Icon(Iconsax.message, size: 20, color: AppColors.foreground),
                    ),
                    Expanded(
                      child: related.isEmpty
                          ? AppButton(label: 'Kembali'.tr, isExpanded: true, onPressed: Get.back<void>)
                          : AppButton(
                              label: 'Buka buku berikutnya'.tr,
                              isExpanded: true,
                              onPressed: () => controller.openBook(BookOpening(book: related.first)),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
