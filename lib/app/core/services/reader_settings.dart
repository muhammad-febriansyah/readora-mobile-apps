import 'dart:convert';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart' hide Transition;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'app_preferences.dart';

enum ReaderFont { poppins, lora, system }

enum ReaderSpacing {
  tight(1.5),
  medium(1.75),
  wide(2.0);

  const ReaderSpacing(this.height);

  final double height;
}

/// Colors of the page. The app itself stays light.
enum ReaderPaper {
  white(AppColors.card, Color(0xFF27272A), AppColors.mutedForeground, AppColors.primary, AppColors.background),
  cream(Color(0xFFF8EED9), Color(0xFF4A3110), Color(0xFF7A5C33), Color(0xFF7A5114), Color(0xFFEFE2C6)),
  green(Color(0xFFE8F1EC), Color(0xFF12382A), Color(0xFF456457), AppColors.primary, Color(0xFFDCE9E2)),
  night(Color(0xFF171512), Color(0xFFE0DACE), Color(0xFFA39C8F), Color(0xFFE9C98F), Color(0xFF0E0D0B));

  const ReaderPaper(this.background, this.text, this.muted, this.accent, this.page);

  final Color background;
  final Color text;
  final Color muted;
  final Color accent;

  /// Behind the card.
  final Color page;

  bool get isDark => this == ReaderPaper.night;
}

/// How the reader likes to read. Kept on the device.
class ReaderSettings extends GetxService {
  ReaderSettings(this._preferences) {
    _restore();
  }

  static const minSize = 14.0;
  static const maxSize = 26.0;
  static const _defaultSize = 17.0;

  final AppPreferences _preferences;

  final size = _defaultSize.obs;
  final font = ReaderFont.poppins.obs;
  final spacing = ReaderSpacing.medium.obs;
  final paper = ReaderPaper.white.obs;

  TextStyle get style {
    final base = TextStyle(fontSize: size.value, height: spacing.value.height, color: paper.value.text);

    return switch (font.value) {
      ReaderFont.poppins => GoogleFonts.poppins(textStyle: base),
      ReaderFont.lora => GoogleFonts.lora(textStyle: base),
      ReaderFont.system => base.copyWith(fontFamily: ''),
    };
  }

  /// Fonts ship one file per weight, so bold is asked for by name.
  TextStyle bold(TextStyle style, {FontWeight weight = FontWeight.w600}) => switch (font.value) {
    ReaderFont.poppins => GoogleFonts.poppins(textStyle: style, fontWeight: weight),
    ReaderFont.lora => GoogleFonts.lora(textStyle: style, fontWeight: weight),
    ReaderFont.system => style.copyWith(fontWeight: weight),
  };

  SystemUiOverlayStyle get navigationBar => SystemUiOverlayStyle.light.copyWith(
    systemNavigationBarColor: paper.value.background,
    systemNavigationBarIconBrightness: paper.value.isDark ? Brightness.light : Brightness.dark,
  );

  void save() {
    _preferences.saveReaderSettings(
      jsonEncode({
        'size': size.value,
        'font': font.value.name,
        'spacing': spacing.value.name,
        'paper': paper.value.name,
      }),
    );
  }

  void _restore() {
    try {
      final data = jsonDecode(_preferences.readerSettings ?? '{}');

      if (data is Map<String, dynamic>) {
        final saved = data['size'];
        size.value = saved is num ? saved.toDouble().clamp(minSize, maxSize) : _defaultSize;
        font.value = ReaderFont.values.asNameMap()[data['font']] ?? ReaderFont.poppins;
        spacing.value = ReaderSpacing.values.asNameMap()[data['spacing']] ?? ReaderSpacing.medium;
        paper.value = ReaderPaper.values.asNameMap()[data['paper']] ?? ReaderPaper.white;
      }
    } on FormatException {
      debugPrint('The reader settings were damaged and start over.');
    }
  }
}
