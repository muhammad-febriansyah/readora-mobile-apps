import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' show Get, GetNavigation, Inst, Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/site_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/utils/share_picture.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/reading_activity.dart';

/// Turns a month into a picture the size of a story. It is drawn on the phone
/// and holds no name and no email.
class ActivityShare extends StatefulWidget {
  const ActivityShare({super.key, required this.month});

  final ActivityMonth month;

  static Future<void> open(ActivityMonth month) =>
      Navigator.of(Get.context!)
          .push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => ActivityShare(month: month)));

  @override
  State<ActivityShare> createState() => _ActivityShareState();
}

class _ActivityShareState extends State<ActivityShare> {
  static const _palettes = [
    (AppColors.primary, AppColors.primaryDark, AppColors.onPrimary),
    (Color(0xFF1B2C44), Color(0xFF0E1826), AppColors.onPrimary),
    (Color(0xFF8E4630), Color(0xFF5E2A19), AppColors.onPrimary),
    (Color(0xFFF2D9B5), Color(0xFFE6C593), Color(0xFF3B2608)),
    (AppColors.card, Color(0xFFF1F2F6), AppColors.foreground),
  ];

  final _card = GlobalKey();
  final _button = GlobalKey();
  int _palette = 0;
  bool _isSharing = false;

  Future<void> _share() async {
    setState(() => _isSharing = true);
    final month = widget.month.month;
    await SharePicture.share(_card, fileName: 'readora-${month.year}-${month.month}', button: _button);

    if (mounted) {
      setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFE9ECEF),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    AppRoundButton(
                      tooltip: 'Tutup'.tr,
                      background: AppColors.card,
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close_rounded, size: 20, color: AppColors.foreground),
                    ),
                    Expanded(
                      child: Text(
                        'Bagikan'.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: FittedBox(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Color(0x66000000), offset: Offset(0, 22), blurRadius: 40, spreadRadius: -16),
                        ],
                      ),
                      // The picture itself has square corners, as stories fill the screen.
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: RepaintBoundary(
                          key: _card,
                          child: ActivityCardPicture(month: widget.month, palette: _palettes[_palette]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (index, (color, _, _)) in _palettes.indexed)
                    Semantics(
                      button: true,
                      selected: index == _palette,
                      label: 'Warna @number'.trParams({'number': '${index + 1}'}),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _palette = index),
                        child: SizedBox.square(
                          dimension: 48,
                          child: Center(
                            child: Container(
                              width: 40,
                              height: 40,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: index == _palette ? Border.all(color: AppColors.foreground, width: 2) : null,
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        AppButton(
                          key: _button,
                          label: 'Bagikan atau simpan foto'.tr,
                          icon: Iconsax.export_1,
                          size: AppButtonSize.lg,
                          isLoading: _isSharing,
                          onPressed: _share,
                        ),
                        Text(
                          'Nama dan emailmu tidak ikut dibagikan.'.tr,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedForeground),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActivityCardPicture extends StatelessWidget {
  const ActivityCardPicture({super.key, required this.month, required this.palette});

  final ActivityMonth month;
  final (Color, Color, Color) palette;

  @override
  Widget build(BuildContext context) {
    final (from, to, ink) = palette;
    final soft = ink.withValues(alpha: 0.8);
    final total = DateText.minutes(month.totalSeconds);

    TextStyle style(double size, {FontWeight weight = FontWeight.w400, Color? color, double? height}) =>
        GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color ?? ink, height: height);

    // A picture has one size, so the text ignores the size the reader chose.
    return MediaQuery.withNoTextScaling(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [from, to]),
        ),
        child: SizedBox(
          width: 270,
          height: 480,
          child: AppBookPattern(
            color: Colors.transparent,
            patternColor: ink.withValues(alpha: 0.07),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
              child: Column(
                children: [
                  Text(DateText.monthYear(month.month), style: style(13, color: soft)),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        style: style(52, weight: FontWeight.w600, height: 1.15),
                        children: [
                          if (total >= 60) ...[
                            TextSpan(text: '${total ~/ 60}'),
                            TextSpan(
                              text: ' ${'jam'.tr} ',
                              style: style(19, weight: FontWeight.w500),
                            ),
                          ],
                          TextSpan(text: '${total % 60}'),
                          TextSpan(
                            text: ' ${(total >= 60 ? 'mnt' : 'menit').tr}',
                            style: style(19, weight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    'waktu bacaku bulan ini'.tr,
                    textAlign: TextAlign.center,
                    style: style(13, color: soft),
                  ),
                  Expanded(
                    child: Center(child: _Covers(month: month)),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _Number(value: month.completedCount, label: 'buku selesai'.tr, ink: ink),
                      ),
                      Expanded(
                        child: _Number(value: month.activeDays, label: 'hari aktif'.tr, ink: ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(Get.find<SiteService>().settings.value.name, style: style(15, weight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The books with the most time, the first one in front.
class _Covers extends StatelessWidget {
  const _Covers({required this.month});

  final ActivityMonth month;

  @override
  Widget build(BuildContext context) {
    final books = month.topBooks;

    if (books.isEmpty) {
      return const SizedBox.shrink();
    }

    Widget cover(int index, double width) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x59000000), offset: Offset(0, 12), blurRadius: 20, spreadRadius: -6)],
      ),
      child: AppCover(title: books[index].title, url: books[index].coverUrl, width: width),
    );

    return SizedBox(
      width: 226,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (books.length > 1) Positioned(left: 4, child: Transform.rotate(angle: -0.15, child: cover(1, 92))),
          if (books.length > 2) Positioned(right: 4, child: Transform.rotate(angle: 0.15, child: cover(2, 92))),
          cover(0, 112),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.value, required this.label, required this.ink});

  final int value;
  final String label;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: GoogleFonts.poppins(fontSize: 22, height: 1.2, fontWeight: FontWeight.w600, color: ink),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: GoogleFonts.poppins(fontSize: 12, color: ink.withValues(alpha: 0.8))),
        ),
      ],
    );
  }
}
