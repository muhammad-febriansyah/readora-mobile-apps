import 'package:flutter/painting.dart';

/// Corner radii from the web app (`--radius-*` in `resources/css/app.css`).
abstract final class AppRadius {
  /// Checkboxes.
  static const xs = 4.0;
  static const sm = 8.0;

  /// Covers, icon tiles, toasts, and tab items.
  static const md = 12.0;

  /// Cards, dialogs, sheets, text areas, and menus.
  static const lg = 16.0;

  /// The large card over the home header.
  static const hero = 22.0;

  /// The sheet over a full width photo.
  static const xl = 30.0;

  /// Buttons, inputs, selects, badges, and chips.
  static const full = 999.0;

  static final smAll = BorderRadius.circular(sm);
  static final mdAll = BorderRadius.circular(md);
  static final lgAll = BorderRadius.circular(lg);
  static final fullAll = BorderRadius.circular(full);
  static final heroAll = BorderRadius.circular(hero);
  static const xlTop = BorderRadius.vertical(top: Radius.circular(xl));
  static const lgTop = BorderRadius.vertical(top: Radius.circular(lg));
}
