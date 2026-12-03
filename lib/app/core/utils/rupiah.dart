/// Prices in rupiah, written the Indonesian way in every language.
abstract final class Rupiah {
  static String format(int amount) {
    final digits = amount.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');

    return '${amount < 0 ? '-' : ''}Rp$digits';
  }
}
