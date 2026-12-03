import 'dart:math' as math;

import 'package:get/get.dart' show Get, Inst;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/category_icon.dart';
import '../../../../core/widgets/app_cover.dart';

/// An author as a small tile: the photo when the admin added one, else their
/// most popular covers stacked, else the first letters of two names.
class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({
    super.key,
    required this.name,
    required this.size,
    this.photoUrl,
    this.covers = const [],
    this.position = 0,
    this.background,
  });

  final String name;

  /// The width; the tile is a little taller than wide, like a book.
  final double size;
  final String? photoUrl;

  /// The most popular first. Only the first three are shown.
  final List<String> covers;

  /// Neighbors in a list get different colors.
  final int position;

  /// A tint of the color unless given.
  final Color? background;

  double get _height => size * 1.1;

  @override
  Widget build(BuildContext context) {
    final color = CategoryIcon.colorAt(position);
    final tint = background ?? Color.lerp(color, AppColors.card, 0.89)!;
    final photo = Get.find<AppConfig>().mediaUrl(photoUrl);
    final fallback = covers.isEmpty
        ? _Initials(name: name, size: size, color: color)
        : _CoverStack(covers: covers, width: size, height: _height);

    // On a page of its own the covers stand free, without a tile to cut them.
    if (photo == null && covers.isNotEmpty && tint == Colors.transparent) {
      return ExcludeSemantics(
        child: SizedBox(width: size, height: _height, child: fallback),
      );
    }

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: SizedBox(
          width: size,
          height: _height,
          child: ColoredBox(
            color: tint,
            child: photo == null
                ? fallback
                : Image.network(photo, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
          ),
        ),
      ),
    );
  }
}

/// Up to three covers fanned from the bottom of the tile, the most popular in front.
class _CoverStack extends StatelessWidget {
  const _CoverStack({required this.covers, required this.width, required this.height});

  final List<String> covers;
  final double width;
  final double height;

  /// Shift as a share of the tile width and turn in degrees, from the back to
  /// the front cover, for one, two, and three covers.
  static const _layouts = [
    [(0.0, 0.0)],
    [(-0.14, -8.0), (0.12, 5.0)],
    [(-0.22, -12.0), (0.22, 10.0), (0.0, 0.0)],
  ];

  @override
  Widget build(BuildContext context) {
    final shown = covers.take(3).toList();
    final layout = _layouts[shown.length - 1];
    final coverWidth = width * 0.53;
    final radius = math.max(3.0, width * 0.08);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The front cover, the most popular, is drawn last so it lies on top.
        for (final (index, (shift, turn)) in layout.indexed)
          Positioned(
            left: width / 2 - coverWidth / 2 + shift * width,
            bottom: height * (index == layout.length - 1 ? 0.05 : 0.1),
            child: Transform.rotate(
              angle: turn * math.pi / 180,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: const [
                    BoxShadow(color: Color(0x66000000), blurRadius: 14, offset: Offset(0, 8), spreadRadius: -8),
                  ],
                ),
                child: AppCover(
                  title: '',
                  url: shown[(index + 1) % shown.length],
                  width: coverWidth,
                  radius: radius,
                  color: AppColors.skeleton,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size, required this.color});

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    final letters = [
      words.firstOrNull,
      if (words.length > 1) words.last,
    ].nonNulls.map((word) => word.characters.first.toUpperCase()).join();

    return Center(
      child: Text(
        letters,
        textScaler: TextScaler.noScaling,
        style: GoogleFonts.poppins(fontSize: size * 0.32, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
