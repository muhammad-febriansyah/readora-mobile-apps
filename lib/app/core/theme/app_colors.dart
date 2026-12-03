import 'package:flutter/widgets.dart';

/// The Readora palette. Values mirror the tokens in `resources/css/app.css`
/// of the web app, so change both together.
abstract final class AppColors {
  static const primary = Color(0xFF016040);
  static const onPrimary = Color(0xFFFFFFFF);

  /// The end of the header gradient on home.
  static const primaryDark = Color(0xFF014A32);

  static const background = Color(0xFFF7F8FD);
  static const foreground = Color(0xFF0A0A0A);
  static const card = Color(0xFFFFFFFF);

  static const secondary = Color(0xFFF5F5F5);
  static const onSecondary = Color(0xFF171717);
  static const muted = Color(0xFFF5F5F5);

  /// `muted` over the page background is too faint on phones, so segmented tabs use this.
  static const mutedSurface = Color(0xFFECEDF1);
  static const mutedForeground = Color(0xFF636363);

  /// Primary tint for hover, badges, and selected chips.
  static const accent = Color(0xFFE6F2ED);
  static const onAccent = Color(0xFF016040);

  static const border = Color(0xFFE5E5E5);
  static const destructive = Color(0xFFE7000B);

  /// Status pairs: a light surface and the text color that is readable on it.
  static const success = Color(0xFFDCFCE7);
  static const onSuccess = Color(0xFF166534);
  static const warning = Color(0xFFFFEDD5);
  static const onWarning = Color(0xFF9A3412);
  static const error = Color(0xFFFEE2E2);
  static const onError = Color(0xFF991B1B);
  static const info = Color(0xFFDBEAFE);
  static const onInfo = Color(0xFF1E40AF);

  /// Only for loving a book, never for errors.
  static const love = Color(0xFFE11D48);
  static const loveSurface = Color(0xFFFFF1F3);

  /// Bars that are not selected, and the days of the calendar from none to long.
  static const chartSoft = Color(0xFF8FC3AC);
  static const heat = [Color(0xFFF1F2F6), Color(0xFFCFE6DB), chartSoft, Color(0xFF3F9271), primary];

  static const neutral = Color(0xFFE2E8F0);
  static const onNeutral = Color(0xFF334155);

  /// Primary at 10% on white, the web skeleton color.
  static const skeleton = Color(0xFFE6EFEC);

  /// The splash screen. The native launch screens use the same color.
  static const splash = Color(0xFFFFFFFF);

  /// The default page behind `AppBookPattern` drawings.
  static const patternBackground = Color(0xFFECEEF1);
  static const splashPattern = Color(0xFFDADEE4);

  /// Solid toast surfaces, dark enough for white text to stay readable.
  static const toastSuccess = Color(0xFF15803D);
  static const toastWarning = Color(0xFFCF4805);
  static const toastError = Color(0xFFDC2626);
  static const toastInfo = Color(0xFF1D4ED8);
  static const onToast = Color(0xFFFFFFFF);
}
