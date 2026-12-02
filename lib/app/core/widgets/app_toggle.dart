import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A checkbox whose whole row can be tapped.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, required this.label, required this.onChanged});

  final bool value;
  final String label;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            spacing: 4,
            children: [
              Checkbox(
                value: value,
                onChanged: onChanged == null ? null : (isChecked) => onChanged!(isChecked ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A setting that turns on or off at once.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.label, required this.onChanged, this.description});

  final bool value;
  final String label;
  final String? description;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelLarge),
                    if (description != null)
                      Text(description!, style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
