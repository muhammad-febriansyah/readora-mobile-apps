import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// White, radius 16, no border and no shadow. With [onTap] it shows the inner
/// primary ring of the web `card-clean` style while pressed or focused.
class AppCard extends StatefulWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isPressed = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: widget.padding, child: widget.child);

    if (widget.onTap == null) {
      return Material(color: AppColors.card, borderRadius: AppRadius.lgAll, child: content);
    }

    return Material(
      color: AppColors.card,
      borderRadius: AppRadius.lgAll,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (isPressed) => setState(() => _isPressed = isPressed),
        onFocusChange: (isFocused) => setState(() => _isFocused = isFocused),
        borderRadius: AppRadius.lgAll,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        focusColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(
              color: _isPressed || _isFocused ? AppColors.primary : AppColors.primary.withValues(alpha: 0),
              width: 2,
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// A card that shows one number, such as a streak or a finished count.
class AppStatCard extends StatelessWidget {
  const AppStatCard({super.key, required this.icon, required this.label, required this.value, this.detail, this.onTap});

  final IconData icon;
  final String label;
  final String value;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.mutedForeground);

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          AppIconTile(icon: icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: muted),
                Text(value, style: text.headlineSmall),
                if (detail != null) Text(detail!, style: text.bodySmall?.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The tinted square behind an icon.
class AppIconTile extends StatelessWidget {
  const AppIconTile({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.accent, borderRadius: AppRadius.mdAll),
      child: Icon(icon, size: 20, color: AppColors.onAccent),
    );
  }
}
