import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the downloaded site logo, so the splash screen has it without waiting
/// for the network. Every failure only means that the logo is fetched again.
class LogoStore {
  const LogoStore();

  static const _prefix = 'site_logo_';

  Future<Uint8List?> read(String url) async {
    try {
      final file = await _file(url);

      return await file.exists() ? await file.readAsBytes() : null;
    } catch (error) {
      debugPrint('The logo was not read: $error');

      return null;
    }
  }

  Future<void> write(String url, Uint8List bytes) async {
    try {
      final file = await _file(url);
      // A rename is atomic, so a half written logo is never read.
      final temporary = await File('${file.path}.tmp').writeAsBytes(bytes, flush: true);
      await temporary.rename(file.path);
      await _deleteOthers(keep: file.path);
    } catch (error) {
      debugPrint('The logo was not saved: $error');
    }
  }

  Future<void> clear() async {
    try {
      await _deleteOthers();
    } catch (error) {
      debugPrint('The logo was not deleted: $error');
    }
  }

  Future<File> _file(String url) async {
    final directory = await getApplicationSupportDirectory();
    // Laravel stores uploads under a random name, so a new logo has a new file.
    final name = (Uri.parse(url).pathSegments.lastOrNull ?? '').replaceAll(RegExp('[^A-Za-z0-9.]'), '_');

    return File('${directory.path}/$_prefix$name');
  }

  Future<void> _deleteOthers({String? keep}) async {
    final directory = await getApplicationSupportDirectory();

    await for (final entry in directory.list()) {
      if (entry is File && entry.path != keep && entry.uri.pathSegments.last.startsWith(_prefix)) {
        await entry.delete();
      }
    }
  }
}
