import 'dart:html' as html;

Future<String?> read(String key) async => html.window.localStorage[key];

Future<void> write(String key, String value) async {
  html.window.localStorage[key] = value;
}
