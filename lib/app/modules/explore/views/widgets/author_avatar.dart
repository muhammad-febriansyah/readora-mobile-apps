import 'package:get/get.dart' show Get, Inst;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/category_icon.dart';
import '../../../../data/models/explore_data.dart';

/// The photo of an author, or the first letters of two names.
class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({super.key, required this.author, required this.size, this.position = 0, this.background});

  final AuthorItem author;
  final double size;

  /// Neighbors in a list get different colors.
  final int position;

  /// A tint of the color unless given.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final color = CategoryIcon.colorAt(position);
    final url = Get.find<AppConfig>().mediaUrl(author.photoUrl);
    final words = author.name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    final letters = [
      words.firstOrNull,
      if (words.length > 1) words.last,
    ].nonNulls.map((word) => word.characters.first.toUpperCase()).join();

    final fallback = ColoredBox(
      color: background ?? Color.lerp(color, AppColors.card, 0.89)!,
      child: Center(
        child: Text(
          letters,
          textScaler: TextScaler.noScaling,
          style: GoogleFonts.poppins(fontSize: size * 0.32, fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );

    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: url == null ? fallback : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
        ),
      ),
    );
  }
}
