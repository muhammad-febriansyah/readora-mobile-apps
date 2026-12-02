import 'package:get/get.dart' show Get, Inst, Obx, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/book_detail.dart';
import '../../controllers/book_detail_controller.dart';

const _gutter = 20.0;

class DetailSummaryTab extends StatelessWidget {
  const DetailSummaryTab({super.key, required this.controller, required this.detail});

  final BookDetailController controller;
  final BookDetail detail;

  @override
  Widget build(BuildContext context) {
    final overview = detail.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail.summaries.isEmpty)
          AppEmptyState(
            icon: Iconsax.timer_1,
            title: 'Ringkasan sedang disiapkan'.tr,
            description: 'Simpan buku ini supaya mudah ditemukan lagi.'.tr,
          )
        else
          _Section(
            title: 'Pilih durasi'.tr,
            child: _Durations(controller: controller, summaries: detail.summaries),
          ),
        if (overview != null)
          _Section(
            title: 'Tentang buku'.tr,
            child: _Overview(text: overview),
          ),
        if (detail.learningPoints.isNotEmpty)
          _Section(
            title: 'Yang kamu pelajari'.tr,
            child: _Points(points: detail.learningPoints, icon: Iconsax.tick_circle),
          ),
        if (detail.targetReaders.isNotEmpty)
          _Section(
            title: 'Cocok untuk'.tr,
            child: _Points(points: detail.targetReaders, icon: Iconsax.user),
          ),
        if (detail.hasDeepDive)
          Padding(
            padding: const EdgeInsets.fromLTRB(_gutter, 24, _gutter, 0),
            child: _DeepDiveTile(
              isLocked: !detail.canReadFull,
              onTap: detail.canReadFull ? controller.openDeepDive : controller.openPlans,
            ),
          ),
        if (detail.related.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppBookRow(title: 'Buku serupa'.tr, books: detail.related, onOpen: controller.openRelated),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 24, _gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
          ),
          child,
        ],
      ),
    );
  }
}

/// One card for each length. Four fit next to each other, more wrap.
class _Durations extends StatelessWidget {
  const _Durations({required this.controller, required this.summaries});

  static const _gap = 8.0;

  final BookDetailController controller;
  final List<DetailSummary> summaries;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = summaries.length.clamp(3, 4);
        final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;

        return Obx(() {
          final selected = controller.selectedSummary;

          return Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final summary in summaries)
                SizedBox(
                  // Rounded down, or the last card could move to the next line.
                  width: width.floorToDouble(),
                  child: _DurationCard(
                    summary: summary,
                    isSelected: summary.id == selected?.id,
                    onTap: () => controller.selectedSummaryId.value = summary.id,
                  ),
                ),
            ],
          );
        });
      },
    );
  }
}

class _DurationCard extends StatelessWidget {
  const _DurationCard({required this.summary, required this.isSelected, required this.onTap});

  final DetailSummary summary;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.onAccent : AppColors.foreground;

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        '@minutes menit'.trParams({'minutes': '${summary.minutes}'}),
        if (summary.hasAudio) 'ada audio'.tr,
        if (summary.isCompleted) 'selesai dibaca'.tr,
        if (summary.isStarted) '@percent persen'.trParams({'percent': '${summary.percent}'}),
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.accent : AppColors.muted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text(
                        '${summary.minutes}',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('menit'.tr, style: GoogleFonts.poppins(fontSize: 12, height: 1.4, color: color)),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        summary.isCompleted
                            ? Iconsax.tick_circle
                            : summary.hasAudio
                            ? Iconsax.headphone
                            : Iconsax.book_1,
                        size: 16,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ),
              if (summary.isStarted)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LinearProgressIndicator(
                    value: summary.percent / 100,
                    minHeight: 4,
                    color: AppColors.primary,
                    backgroundColor: AppColors.border,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four lines at first. The button only shows when there is more.
class _Overview extends StatefulWidget {
  const _Overview({required this.text});

  final String text;

  @override
  State<_Overview> createState() => _OverviewState();
}

class _OverviewState extends State<_Overview> {
  static const _lines = 4;

  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.65, color: const Color(0xFF3F3F46));

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: _lines,
        )..layout(maxWidth: constraints.maxWidth);
        final isLong = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                maxLines: _isExpanded ? null : _lines,
                overflow: _isExpanded ? null : TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (isLong)
              TextButton(
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 44)),
                child: Text(_isExpanded ? 'Tampilkan lebih sedikit'.tr : 'Selengkapnya'.tr),
              ),
          ],
        );
      },
    );
  }
}

class _Points extends StatelessWidget {
  const _Points({required this.points, required this.icon});

  final List<String> points;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5);

    return Column(
      spacing: 10,
      children: [
        for (final point in points)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              Expanded(child: Text(point, style: style)),
            ],
          ),
      ],
    );
  }
}

class _DeepDiveTile extends StatelessWidget {
  const _DeepDiveTile({required this.isLocked, required this.onTap});

  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      child: Material(
        color: AppColors.accent,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 14,
              children: [
                const Icon(Iconsax.microscope, size: 24, color: AppColors.onAccent),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Deep Dive'.tr, style: text.titleSmall?.copyWith(color: AppColors.onAccent)),
                      Text(
                        isLocked ? 'Khusus member'.tr : 'Bahasan lebih dalam tentang buku ini'.tr,
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
                Icon(isLocked ? Iconsax.crown_1 : Iconsax.arrow_right_3, size: 18, color: AppColors.onAccent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DetailAuthorTab extends StatelessWidget {
  const DetailAuthorTab({super.key, required this.controller, required this.detail});

  final BookDetailController controller;
  final BookDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    if (detail.authors.isEmpty) {
      return AppEmptyState(icon: Iconsax.user, title: 'Profil penulis belum tersedia'.tr);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 24, _gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 28,
        children: [
          for (final author in detail.authors)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                Row(
                  spacing: 14,
                  children: [
                    AppAvatar(name: author.name, imageUrl: Get.find<AppConfig>().mediaUrl(author.photoUrl), size: 56),
                    Expanded(child: Text(author.name, style: text.titleMedium)),
                  ],
                ),
                if (author.bio case final bio?)
                  Text(bio, style: text.bodyMedium?.copyWith(height: 1.65))
                else
                  Text(
                    'Profil penulis belum tersedia'.tr,
                    style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                  ),
                AppButton(
                  label: 'Lihat buku lainnya'.tr,
                  icon: Iconsax.book_1,
                  variant: AppButtonVariant.outline,
                  onPressed: () => controller.openAuthor(author),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
