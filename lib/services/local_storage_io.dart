import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// File-based storage used on desktop and mobile platforms.
class LocalStore {
  static Future<String?> read(String key) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$key');
    if (await file.exists()) {
      return file.readAsString();
    }
    return null;
  }

  static Future<void> write(String key, String value) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$key');
    await file.writeAsString(value);
  }
}
