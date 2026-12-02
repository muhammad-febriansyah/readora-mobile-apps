import 'package:get/get.dart' show Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../controllers/profile_controller.dart';

/// Joins the plan of someone else with the code they shared.
abstract final class RedeemSheet {
  static Future<void> show(ProfileController controller) => AppSheet.show<void>(
    title: 'Tukar kode keluarga'.tr,
    builder: (_) => _Form(controller: controller),
  );
}

class _Form extends StatefulWidget {
  const _Form({required this.controller});

  final ProfileController controller;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _code = TextEditingController();
  String? _error;
  bool _isSending = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();

    if (code.isEmpty || _isSending) {
      setState(() => _error = code.isEmpty ? 'Isi kodenya dulu.'.tr : _error);

      return;
    }

    setState(() {
      _isSending = true;
      _error = null;
    });

    final message = await widget.controller.redeem(code);

    if (!mounted) {
      return;
    }

    if (message == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isSending = false;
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
          label: 'Kode undangan'.tr,
          hint: 'Kode dari pemilik paket keluarga'.tr,
          errorText: _error,
          maxLength: 20,
          textCapitalization: TextCapitalization.characters,
          onSubmitted: (_) => _submit(),
        ),
        AppButton(label: 'Gabung'.tr, size: AppButtonSize.lg, isLoading: _isSending, onPressed: _submit),
      ],
    );
  }
}
