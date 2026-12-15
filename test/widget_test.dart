import 'package:flutter_test/flutter_test.dart';
import 'package:smart_agriculture_app/main.dart';

void main() {
  testWidgets('Smart Agriculture app loads',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const SmartAgricultureApp(),
    );

    expect(
      find.text('🌾 Smart Agriculture'),
      findsOneWidget,
    );
  });
}