// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

/// Browser storage used when the app runs on the web.
class LocalStore {
  static Future<String?> read(String key) async {
    return html.window.localStorage[key];
  }

  static Future<void> write(String key, String value) async {
    html.window.localStorage[key] = value;
  }
}
