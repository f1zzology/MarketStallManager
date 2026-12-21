import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/product_list_screen.dart';

void main() {
  testWidgets('the list shows the sample products', (tester) async {
    final inventory = seedInventory();
    await tester.pumpWidget(
      MaterialApp(home: ProductListScreen(inventory: inventory)),
    );

    expect(find.text('ALL PRODUCTS (3)'), findsOneWidget);
    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('\$1.50'), findsOneWidget);
    expect(find.text('8 of 40 on shelf · 20%'), findsOneWidget);
    expect(find.text('LOW STOCK'), findsNWidgets(3));
    expect(find.text('Water Bottle'), findsOneWidget);
    expect(find.text('Sell'), findsNothing);
    expect(find.text('Record Sale'), findsNothing);
    expect(find.text('+  Add product'), findsOneWidget);
  });
}
