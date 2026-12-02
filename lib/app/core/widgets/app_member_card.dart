import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_book_pattern.dart';

/// The colors of membership cards. Each plan of a list gets the next one.
abstract final class MemberColors {
  static const all = [
    (Color(0xFF2C4A72), Color(0xFF16263D)),
    (Color(0xFF0A7A54), Color(0xFF013D29)),
    (Color(0xFFA9583C), Color(0xFF6B2F1B)),
    (Color(0xFF5B4B8A), Color(0xFF32284F)),
  ];

  static const own = (Color(0xFF0A7A54), Color(0xFF013D29));

  static (Color, Color) at(int index) => all[index % all.length];
}

/// A card for a plan: its name, how long it lasts, and something at the end.
class AppMemberCard extends StatelessWidget {
  const AppMemberCard({
    super.key,
    required this.heading,
    required this.title,
    required this.subtitle,
    this.colors = MemberColors.own,
    this.amount,
    this.trailing,
    this.minHeight = 0,
    this.hasOutline = false,
  });

  final String heading;
  final String title;
  final String subtitle;
  final (Color, Color) colors;
  final String? amount;
  final Widget? trailing;
  final double minHeight;

  /// Keeps the card apart from a green backdrop.
  final bool hasOutline;

  @override
  Widget build(BuildContext context) {
    final (from, to) = colors;

    TextStyle style(double size, {FontWeight weight = FontWeight.w400, double opacity = 1}) => GoogleFonts.poppins(
      fontSize: size,
      height: 1.3,
      fontWeight: weight,
      color: AppColors.onPrimary.withValues(alpha: opacity),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.heroAll,
        boxShadow: const [
          BoxShadow(color: Color(0x80000000), offset: Offset(0, 20), blurRadius: 34, spreadRadius: -18),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.heroAll,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [from, to]),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: AppBookPattern(
                  color: Colors.transparent,
                  patternColor: Color(0x1AFFFFFF),
                  child: SizedBox.shrink(),
                ),
              ),
              Container(
                constraints: BoxConstraints(minHeight: minHeight),
                decoration: hasOutline
                    ? BoxDecoration(
                        borderRadius: AppRadius.heroAll,
                        border: Border.all(color: AppColors.onPrimary.withValues(alpha: 0.18)),
                      )
                    : null,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(heading, style: style(13.5, opacity: 0.88))),
                        Icon(Iconsax.book_1, size: 20, color: AppColors.onPrimary.withValues(alpha: 0.9)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (amount != null) Text(subtitle, style: style(13, opacity: 0.88)),
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: style(25, weight: FontWeight.w600),
                              ),
                              if (amount case final amount?) ...[
                                const SizedBox(height: 8),
                                Text(amount, style: style(17, weight: FontWeight.w600)),
                              ] else
                                Text(subtitle, style: style(13, opacity: 0.88)),
                            ],
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
