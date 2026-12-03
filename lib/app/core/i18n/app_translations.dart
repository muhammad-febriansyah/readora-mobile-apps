import 'package:get/get.dart';

import 'en.dart';
import 'ms.dart';

/// Texts are written in Indonesian in the code and looked up with `.tr`, so a
/// missing translation shows Indonesian instead of a key. Values that change go
/// in as `@name` with `trParams`. Add every new text to both files.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => const {
    // "Minggu" alone is the word for a week.
    'id': {'Hari Minggu': 'Minggu'},
    'en': enTexts,
    'ms': msTexts,
  };
}
