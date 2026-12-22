import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/product_detail_screen.dart';

void main() {
  testWidgets('the detail screen shows price, stock and history',
      (tester) async {
    final inventory = seedInventory();
    final product = inventory.products.first;

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          inventory: inventory,
          productId: product.id,
        ),
      ),
    );

    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('\$1.50'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('of 40 shelf capacity'), findsOneWidget);
    expect(find.text('Warns at 12 or fewer (30%)'), findsOneWidget);
    expect(find.text('LOW STOCK'), findsOneWidget);
    expect(find.text('RESTOCK HISTORY (1)'), findsOneWidget);
    expect(find.text('+8'), findsOneWidget);
  });

  testWidgets('a missing product shows the fallback', (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          inventory: inventory,
          productId: 'missing',
        ),
      ),
    );

    expect(find.text('Product not found'), findsOneWidget);
  });
}