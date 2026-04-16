import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/main.dart';

void main() {
  testWidgets('App loads without crash', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskflowApp());

    // Cek apakah teks "Taskflow" muncul (dari splash screen)
    expect(find.text('Taskflow'), findsOneWidget);
  });
}