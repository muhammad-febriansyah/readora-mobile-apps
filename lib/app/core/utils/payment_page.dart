import 'package:get/get.dart' show Trans;
import 'package:url_launcher/url_launcher.dart';

import 'app_toast.dart';

/// Opens the SingaPay page in a browser tab over the app, so the reader
/// comes back to the app when it closes.
abstract final class PaymentPage {
  static Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    var isOpened = false;

    try {
      isOpened = uri != null && uri.scheme == 'https' && await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } on Exception catch (_) {
      isOpened = false;
    }

    if (!isOpened) {
      AppToast.error('Halaman pembayaran tidak bisa dibuka'.tr, message: 'Coba lagi sebentar lagi.'.tr);
    }

    return isOpened;
  }
}
