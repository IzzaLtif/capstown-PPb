import 'package:flutter_test/flutter_test.dart';
import 'package:coffee_supply_platform/main.dart';

void main() {
  testWidgets('App renders Beranda screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CoffeeSupplyApp());
    expect(find.text('Coffee Supply'), findsOneWidget);
    expect(find.text('Lihat Katalog'), findsOneWidget);
  });
}
