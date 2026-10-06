import 'package:core_logic/core_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('boots Wings Dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const CoreLogicApp());
    expect(find.text('Wings Dashboard'), findsOneWidget);
  });
}
