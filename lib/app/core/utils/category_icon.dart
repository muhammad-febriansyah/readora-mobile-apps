import 'package:flutter/widgets.dart';
import 'package:iconsax/iconsax.dart';

/// Picks an icon from the words in a category name, in Indonesian, English, or
/// Malay. The API has no icons, so unknown names get a book.
abstract final class CategoryIcon {
  static const _icons = <(List<String>, IconData)>[
    (['indonesian fiction', 'fiksi indonesia'], Iconsax.flag),
    (['classic', 'klasik'], Iconsax.quote_up),
    (['mindset', 'self-development', 'pola pikir'], Iconsax.medal_star),
    (['investasi', 'investing', 'pelaburan'], Iconsax.trend_up),
    (['fiksi', 'fiction', 'sastra', 'literature', 'novel', 'cerita'], Iconsax.book_1),
    (['biografi', 'biography', 'memoir', 'tokoh'], Iconsax.user_tag),
    (['keuangan', 'uang', 'wang', 'money', 'finance', 'ekonomi', 'econom'], Iconsax.wallet_2),
    (['karier', 'karir', 'kerjaya', 'career', 'bisnis', 'business', 'perniagaan', 'usaha'], Iconsax.briefcase),
    (['hubungan', 'relationship', 'keluarga', 'family', 'parenting', 'anak'], Iconsax.lovely),
    (['psikologi', 'psycholog', 'pikiran', 'minda', 'mind'], Iconsax.emoji_happy),
    (['kesehatan', 'kesihatan', 'health', 'meditasi', 'meditation', 'nutrisi'], Iconsax.health),
    (['teknologi', 'technology', 'digital', 'komputer'], Iconsax.cpu),
    (['sains', 'science', 'ilmu', 'alam', 'nature'], Iconsax.tree),
    (['sejarah', 'history', 'budaya', 'culture', 'humanity', 'politik', 'society'], Iconsax.courthouse),
    (['agama', 'religi', 'spiritual', 'islam', 'filsafat', 'falsafah', 'philosoph'], Iconsax.sun_1),
    (['kreatif', 'creativ', 'seni', 'art', 'desain', 'design'], Iconsax.brush_2),
    (['kebiasaan', 'tabiat', 'habit', 'produktivitas', 'productivity', 'waktu'], Iconsax.clock),
    (['pendidikan', 'education', 'belajar', 'learning'], Iconsax.teacher),
    (['komunikasi', 'communication', 'bahasa', 'language'], Iconsax.messages_2),
    (['inspirasi', 'inspiration', 'pengembangan diri', 'personal growth', 'motivasi'], Iconsax.lamp_on),
    (['olahraga', 'sport', 'sukan'], Iconsax.weight),
  ];

  /// Dark enough for an icon on a light tile of the same color.
  static const _colors = [
    Color(0xFF016040),
    Color(0xFFB45309),
    Color(0xFF1D4ED8),
    Color(0xFFBE123C),
    Color(0xFF6D28D9),
    Color(0xFF0F766E),
    Color(0xFFA21CAF),
    Color(0xFF4D7C0F),
  ];

  static IconData of(String name) => _icons.elementAtOrNull(_indexOf(name))?.$2 ?? Iconsax.book;

  /// Neighbors in a list get different colors. [position] is the place in it.
  static Color colorAt(int position) => _colors[position % _colors.length];

  static int _indexOf(String name) {
    final lower = name.toLowerCase();
    final index = _icons.indexWhere((entry) => entry.$1.any(lower.contains));

    // Past the end, so unknown names find no icon.
    return index < 0 ? _icons.length : index;
  }
}
