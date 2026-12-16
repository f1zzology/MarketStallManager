import 'package:flutter_test/flutter_test.dart';

import 'package:market_stall_manager/main.dart';

void main() {
  testWidgets('lists seeded products with dollar prices', (tester) async {
    await tester.pumpWidget(MarketStallApp(inventory: seedInventory()));

    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('\$1.50'), findsOneWidget);
    expect(find.text('8/40 in stock'), findsOneWidget);
    expect(find.text('Water Bottle'), findsOneWidget);
  });
}
