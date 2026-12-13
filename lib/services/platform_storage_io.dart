import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<File> _file(String key) async {
  final directory = await getApplicationDocumentsDirectory();
  return File('${directory.path}/$key');
}

Future<String?> read(String key) async {
  final file = await _file(key);
  if (!await file.exists()) return null;
  return file.readAsString();
}

Future<void> write(String key, String value) async {
  final file = await _file(key);
  await file.writeAsString(value);
}
