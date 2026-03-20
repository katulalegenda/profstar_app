import 'package:flutter_test/flutter_test.dart';
import 'package:profstar_app/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const ProfstarApp());

    expect(find.text('PROFSTAR'), findsOneWidget);
  });
}