import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'app_book_pattern.dart';

/// The green backdrop with books drawn on it, behind the top of a page.
class AppGreenBackdrop extends StatelessWidget {
  const AppGreenBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const ClipRect(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: AppBookPattern(color: Colors.transparent, patternColor: Color(0x14FFFFFF), child: SizedBox.expand()),
      ),
    );
  }
}
