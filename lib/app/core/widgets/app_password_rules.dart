import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The password rules of the production server, ticked off while typing.
///
/// This only guides the reader. The server decides, and it also refuses
/// passwords that are known from data leaks.
class AppPasswordRules extends StatelessWidget {
  const AppPasswordRules({super.key, required this.controller});

  static final _rules = <(String, bool Function(String))>[
    ('Minimal 12 karakter', (value) => value.characters.length >= 12),
    (
      'Huruf besar dan huruf kecil',
      (value) => RegExp(r'\p{Lu}', unicode: true).hasMatch(value) && RegExp(r'\p{Ll}', unicode: true).hasMatch(value),
    ),
    ('Angka', (value) => RegExp(r'\p{N}', unicode: true).hasMatch(value)),
    ('Simbol, misalnya ! atau #', (value) => RegExp(r'\p{Z}|\p{S}|\p{P}', unicode: true).hasMatch(value)),
  ];

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.bodySmall;

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          for (final (label, isMet) in _rules)
            Semantics(
              checked: isMet(value.text),
              child: Row(
                spacing: 8,
                children: [
                  Icon(
                    isMet(value.text) ? Iconsax.tick_circle : Iconsax.record,
                    size: 16,
                    color: isMet(value.text) ? AppColors.primary : AppColors.mutedForeground,
                  ),
                  Expanded(
                    child: Text(
                      label.tr,
                      style: text?.copyWith(color: isMet(value.text) ? AppColors.primary : AppColors.mutedForeground),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
