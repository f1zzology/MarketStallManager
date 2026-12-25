import 'package:flutter_test/flutter_test.dart';
import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/low_stock_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('LowStockScreen shows low-stock products and opens Restock',
      (tester) async {
    final inventory = seedInventory();
    final sales = SalesService(inventory);

    await tester.pumpWidget(
      MaterialApp(
        home: LowStockScreen(inventory: inventory, sales: sales),
      ),
    );

    expect(find.text('Low stock'), findsNWidgets(2));
    expect(
      find.text('3 products are at or below the stock warning'),
      findsOneWidget,
    );
    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('Lays Chips'), findsOneWidget);
    expect(find.text('Water Bottle'), findsOneWidget);

    await tester.tap(find.text('Restock').first);
    await tester.pumpAndSettle();

    expect(find.text('Confirm restock'), findsOneWidget);
  });
}
