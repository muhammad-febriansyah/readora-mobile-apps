import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../controllers/reader_controller.dart';

/// Lets the reader point out a mistake in the chapter on screen.
abstract final class ReaderReportSheet {
  static const _categories = {
    'typo': 'Salah ketik',
    'inaccurate': 'Isi tidak akurat',
    'incomplete': 'Isi kurang lengkap',
    'translation': 'Terjemahan',
    'audio': 'Audio',
    'other': 'Lainnya',
  };

  static Future<void> show(ReaderController controller) async {
    final report = await AppSheet.show<(String, String?)>(
      title: 'Laporkan ringkasan'.tr,
      builder: (context) => const _Form(categories: _categories),
    );

    if (report case (final category, final message)) {
      await controller.report(category, message);
    }
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.categories});

  final Map<String, String> categories;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static const _minLength = 5;

  final _message = TextEditingController();
  String _category = 'typo';
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _send() {
    final message = _message.text.trim();

    // Only the last category means nothing without words.
    if (message.isEmpty ? _category == 'other' : message.length < _minLength) {
      setState(() => _error = 'Tulis minimal @count huruf.'.trParams({'count': '$_minLength'}));

      return;
    }

    Navigator.of(context).pop((_category, message.isEmpty ? null : message));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: value, value: name) in widget.categories.entries)
              AppChip(label: name.tr, isSelected: value == _category, onTap: () => setState(() => _category = value)),
          ],
        ),
        AppTextField(
          controller: _message,
          hint: 'Ceritakan apa yang salah'.tr,
          errorText: _error,
          isFilled: true,
          maxLines: 4,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) {
            if (_error != null) {
              setState(() => _error = null);
            }
          },
        ),
        AppButton(label: 'Kirim laporan'.tr, icon: Iconsax.send_1, onPressed: _send),
      ],
    );
  }
}
