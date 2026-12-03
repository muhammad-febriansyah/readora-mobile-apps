import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

/// Asks for a coupon or an affiliate code. [onSubmit] returns why it was
/// refused, or null.
abstract final class CodeSheet {
  static Future<void> show({
    required String title,
    required String button,
    required Future<String?> Function(String code) onSubmit,
    int maxLength = 40,
  }) => AppSheet.show<void>(
    title: title,
    builder: (_) => _Form(title: title, button: button, onSubmit: onSubmit, maxLength: maxLength),
  );
}

class _Form extends StatefulWidget {
  const _Form({required this.title, required this.button, required this.onSubmit, required this.maxLength});

  final String title;
  final String button;
  final Future<String?> Function(String code) onSubmit;
  final int maxLength;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _code = TextEditingController();
  String? _error;
  bool _isChecking = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();

    if (code.isEmpty) {
      setState(() => _error = 'Isi kodenya dulu.'.tr);

      return;
    }

    if (_isChecking) {
      return;
    }

    setState(() {
      _isChecking = true;
      _error = null;
    });

    final message = await widget.onSubmit(code);

    if (!mounted) {
      return;
    }

    if (message == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isChecking = false;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppTextField(
          controller: _code,
          hint: widget.title,
          errorText: _error,
          maxLength: widget.maxLength,
          textCapitalization: TextCapitalization.characters,
          onSubmitted: (_) => _submit(),
        ),
        AppButton(label: widget.button, size: AppButtonSize.lg, isLoading: _isChecking, onPressed: _submit),
      ],
    );
  }
}
