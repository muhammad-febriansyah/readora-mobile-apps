import 'package:material_ui/material_ui.dart';

import 'app_button.dart';
import 'app_text_field.dart';

/// Text areas with one button. Closes when [onSubmit] worked.
class AppTextForm extends StatefulWidget {
  const AppTextForm({
    super.key,
    required this.fields,
    required this.action,
    required this.onSubmit,
    this.allowsEmpty = false,
  });

  /// Label, first text, and the most characters.
  final List<(String, String, int)> fields;
  final String action;

  /// Whether saving nothing is fine, for example to remove a note.
  final bool allowsEmpty;
  final Future<bool> Function(List<String> values) onSubmit;

  @override
  State<AppTextForm> createState() => _AppTextFormState();
}

class _AppTextFormState extends State<AppTextForm> {
  late final _texts = [
    for (final (_, text, limit) in widget.fields)
      TextEditingController(text: text.length > limit ? text.substring(0, limit) : text),
  ];
  bool _isSaving = false;

  @override
  void dispose() {
    for (final text in _texts) {
      text.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final values = [for (final text in _texts) text.text.trim()];

    if (!widget.allowsEmpty && values.any((value) => value.isEmpty)) {
      return;
    }

    setState(() => _isSaving = true);
    final isDone = await widget.onSubmit(values);

    if (!mounted) {
      return;
    }

    if (isDone) {
      Navigator.of(context).pop();
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        for (final (index, (label, _, limit)) in widget.fields.indexed)
          AppTextField(
            controller: _texts[index],
            label: label,
            maxLines: 4,
            maxLength: limit,
            textCapitalization: TextCapitalization.sentences,
          ),
        AppButton(label: widget.action, size: AppButtonSize.lg, isLoading: _isSaving, onPressed: _submit),
      ],
    );
  }
}
