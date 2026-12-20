import 'package:flutter_test/flutter_test.dart';
import 'package:coffee_supply_platform/main.dart';

void main() {
  testWidgets('App initializes AuthGate cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const CoffeeSupplyApp());
    expect(find.byType(CoffeeSupplyApp), findsOneWidget);
  });
}
