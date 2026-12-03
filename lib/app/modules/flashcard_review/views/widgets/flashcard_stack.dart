import 'dart:math' as math;

import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/annotation.dart';

/// The white card on two faded ones. A tap turns it over.
class FlashcardStack extends StatelessWidget {
  const FlashcardStack({super.key, required this.card, required this.isBackShown, required this.onTap});

  static const _radius = 26.0;
  static const _maxHeight = 460.0;

  final Flashcard card;
  final bool isBackShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 420);

    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: math.min(constraints.maxHeight, _maxHeight),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (step, alpha) in [(2, 0.08), (1, 0.15)])
                Positioned(
                  left: 8.0 * step,
                  right: 8.0 * step,
                  top: -14.0 * step,
                  bottom: 14.0 * step,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary.withValues(alpha: alpha),
                      borderRadius: BorderRadius.circular(_radius),
                    ),
                  ),
                ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: duration,
                  transitionBuilder: _turn,
                  layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
                  child: _Face(
                    key: ValueKey((card.id, isBackShown)),
                    card: card,
                    isBackShown: isBackShown,
                    onTap: onTap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The old face turns away for the first half, the new one turns in for the second.
  static Widget _turn(Widget child, Animation<double> animation) {
    final angle = Tween(begin: math.pi, end: 0.0).animate(animation);

    return AnimatedBuilder(
      animation: angle,
      child: child,
      builder: (context, child) {
        final isHidden = angle.value > math.pi / 2;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(isHidden ? math.pi / 2 : angle.value),
          child: Visibility(
            visible: !isHidden,
            maintainState: true,
            maintainSize: true,
            maintainAnimation: true,
            child: child!,
          ),
        );
      },
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({super.key, required this.card, required this.isBackShown, required this.onTap});

  final Flashcard card;
  final bool isBackShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FlashcardStack._radius),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), offset: Offset(0, 30), blurRadius: 50, spreadRadius: -24),
        ],
      ),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(FlashcardStack._radius),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          liveRegion: true,
          onTapHint: isBackShown ? null : 'Lihat jawaban'.tr,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The book names the front. The back still says it is the answer.
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (card.book?.title case final title?)
                        _Pill(label: title, color: AppColors.accent, textColor: AppColors.onAccent),
                      if (isBackShown)
                        _Pill(label: 'Jawaban'.tr, color: AppColors.success, textColor: AppColors.onSuccess)
                      else if (card.book == null)
                        _Pill(label: 'Pertanyaan'.tr, color: AppColors.accent, textColor: AppColors.onAccent),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          isBackShown ? card.back : card.front,
                          style: isBackShown
                              ? text.bodyLarge?.copyWith(height: 1.6)
                              : GoogleFonts.poppins(
                                  fontSize: 22,
                                  height: 1.35,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.foreground,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        const Icon(Iconsax.repeat, size: 16, color: Color(0xFF9A9DA3)),
                        Flexible(
                          child: Text(
                            'Ketuk kartu untuk membalik'.tr,
                            textAlign: TextAlign.center,
                            style: text.bodySmall?.copyWith(color: const Color(0xFF9A9DA3)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, required this.textColor});

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.fullAll),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: textColor),
      ),
    );
  }
}
