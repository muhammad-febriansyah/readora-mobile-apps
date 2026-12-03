import 'package:get/get.dart' show Get, Inst, Trans;
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/app_toast.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/models/home_data.dart';
import '../../../../data/providers/api_exception.dart';
import '../../../../data/repositories/annotation_repository.dart';

/// Writes a private note about a book.
abstract final class NoteSheet {
  static Future<void> show(BookItem book) => AppSheet.show<void>(
    title: 'Tulis catatan'.tr,
    builder: (_) => _Form(book: book),
  );
}

class _Form extends StatefulWidget {
  const _Form({required this.book});

  final BookItem book;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _text = TextEditingController();
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final body = _text.text.trim();
    final bookId = widget.book.id;

    if (body.isEmpty || bookId == null) {
      setState(() => _error = 'Tulis catatannya dulu.'.tr);

      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await AnnotationRepository(Get.find()).addNote(bookId: bookId, body: body);
      AppToast.success('Disimpan ke catatan'.tr);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = exception.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AppTextField(
          controller: _text,
          hint: 'Apa yang ingin kamu ingat?'.tr,
          maxLines: 5,
          maxLength: 5000,
          errorText: _error,
          textCapitalization: TextCapitalization.sentences,
        ),
        AppButton(label: 'Simpan catatan'.tr, size: AppButtonSize.lg, isLoading: _isSaving, onPressed: _save),
      ],
    );
  }
}
