import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:toastification/toastification.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Solid, borderless toasts: green for success, orange for warning, red for
/// error, blue for info. They need no context, so controllers can call them.
abstract final class AppToast {
  static void success(String title, {String? message}) =>
      _show(ToastificationType.success, AppColors.toastSuccess, title, message);

  static void warning(String title, {String? message}) =>
      _show(ToastificationType.warning, AppColors.toastWarning, title, message);

  static void error(String title, {String? message}) =>
      _show(ToastificationType.error, AppColors.toastError, title, message);

  static void info(String title, {String? message}) =>
      _show(ToastificationType.info, AppColors.toastInfo, title, message);

  static void _show(ToastificationType type, Color color, String title, String? message) {
    toastification.show(
      type: type,
      style: ToastificationStyle.fillColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 4),
      title: Text(
        title,
        style: GoogleFonts.poppins(color: AppColors.onToast, fontSize: 14, fontWeight: FontWeight.w600),
      ),
      description: message == null
          ? null
          : Text(message, style: GoogleFonts.poppins(color: AppColors.onToast, fontSize: 13)),
      // The filled style paints the surface with primaryColor and uses
      // backgroundColor for the icon and the close button.
      primaryColor: color,
      backgroundColor: AppColors.onToast,
      borderSide: BorderSide.none,
      borderRadius: AppRadius.mdAll,
      boxShadow: highModeShadow,
      showProgressBar: false,
      closeOnClick: true,
    );
  }
}
