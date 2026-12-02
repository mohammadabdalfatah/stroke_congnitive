import 'package:flutter_test/flutter_test.dart';
import 'package:stroke_cognitive_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // بناء التطبيق وتشغيله
    await tester.pumpWidget(const StrokeCognitiveApp());
  });
}