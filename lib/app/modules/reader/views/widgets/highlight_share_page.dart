import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' show Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/share_picture.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/highlight.dart';
import 'highlight_card.dart';

/// Chooses how the card looks, then shares it as a picture.
class HighlightSharePage extends StatefulWidget {
  const HighlightSharePage({
    super.key,
    required this.text,
    required this.bookTitle,
    required this.chapterTitle,
    required this.color,
  });

  final String text;
  final String bookTitle;
  final String? chapterTitle;
  final HighlightColor color;

  @override
  State<HighlightSharePage> createState() => _HighlightSharePageState();
}

class _HighlightSharePageState extends State<HighlightSharePage> {
  final _card = GlobalKey();
  final _button = GlobalKey();
  HighlightCardStyle _style = HighlightCardStyle.green;
  bool _isSquare = false;
  bool _showsChapter = false;

  /// Null for the letters of the style.
  bool? _isSerif;
  bool _isSharing = false;

  Future<void> _share() async {
    setState(() => _isSharing = true);
    await SharePicture.share(_card, fileName: 'readora-sorotan', button: _button);

    if (mounted) {
      setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFE9ECEF),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _bar(context),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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
                          child: HighlightCard(
                            text: widget.text,
                            bookTitle: widget.bookTitle,
                            chapterTitle: _showsChapter ? widget.chapterTitle : null,
                            style: _style,
                            color: widget.color,
                            isSquare: _isSquare,
                            isSerif: _isSerif ?? _style.isSerif,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: AppColors.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                        child: Row(
                          spacing: 12,
                          children: [
                            for (final style in HighlightCardStyle.values)
                              _StyleChoice(
                                style: style,
                                color: widget.color,
                                isSelected: style == _style,
                                onTap: () => setState(() => _style = style),
                              ),
                          ],
                        ),
                      ),
                      if (widget.chapterTitle != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AppSwitch(
                            value: _showsChapter,
                            label: 'Tampilkan nama bab'.tr,
                            onChanged: (value) => setState(() => _showsChapter = value),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: AppButton(
                          key: _button,
                          label: 'Bagikan atau simpan foto'.tr,
                          icon: Iconsax.export_1,
                          size: AppButtonSize.lg,
                          isLoading: _isSharing,
                          onPressed: _share,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Nama dan emailmu tidak ikut dibagikan.'.tr,
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        spacing: 12,
        children: [
          AppRoundButton(
            tooltip: 'Tutup'.tr,
            background: AppColors.card,
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.close_rounded, size: 20, color: AppColors.foreground),
          ),
          Expanded(
            child: AppTabs(
              labels: ['Story'.tr, 'Kotak'.tr],
              selectedIndex: _isSquare ? 1 : 0,
              onChanged: (index) => setState(() => _isSquare = index == 1),
            ),
          ),
          AppRoundButton(
            tooltip: 'Ganti huruf'.tr,
            background: AppColors.card,
            onTap: () => setState(() => _isSerif = !(_isSerif ?? _style.isSerif)),
            child: Text(
              'A',
              textScaler: TextScaler.noScaling,
              style: (_isSerif ?? _style.isSerif)
                  ? GoogleFonts.lora(fontSize: 19, fontWeight: FontWeight.w600, color: AppColors.foreground)
                  : GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _StyleChoice extends StatelessWidget {
  const _StyleChoice({required this.style, required this.color, required this.isSelected, required this.onTap});

  final HighlightCardStyle style;
  final HighlightColor color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: style.label.tr,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          spacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: isSelected ? AppColors.primary : Colors.transparent, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(width: 54, height: 68, child: HighlightCard.backdrop(style, color)),
              ),
            ),
            Text(
              style.label.tr,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: AppColors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
