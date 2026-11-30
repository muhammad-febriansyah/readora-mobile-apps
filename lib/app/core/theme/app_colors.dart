import 'package:flutter/widgets.dart';

/// The Readora palette. Values mirror the tokens in `resources/css/app.css`
/// of the web app, so change both together.
abstract final class AppColors {
  static const primary = Color(0xFF016040);
  static const onPrimary = Color(0xFFFFFFFF);

  static const background = Color(0xFFF7F8FD);
  static const foreground = Color(0xFF0A0A0A);
  static const card = Color(0xFFFFFFFF);

  static const secondary = Color(0xFFF5F5F5);
  static const onSecondary = Color(0xFF171717);
  static const muted = Color(0xFFF5F5F5);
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

  /// Solid toast surfaces, dark enough for white text to stay readable.
  static const toastSuccess = Color(0xFF15803D);
  static const toastWarning = Color(0xFFCF4805);
  static const toastError = Color(0xFFDC2626);
  static const onToast = Color(0xFFFFFFFF);
}
