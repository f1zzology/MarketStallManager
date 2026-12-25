import 'package:flutter_test/flutter_test.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/revenue_list_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('RevenueListScreen shows today sales summary and items',
      (tester) async {
    final inventory = seedInventory();
    final sales = SalesService(inventory);
    seedSales(sales);

    await tester.pumpWidget(
      MaterialApp(
        home: RevenueListScreen(inventory: inventory, sales: sales),
      ),
    );

    expect(find.text('Daily Sales'), findsOneWidget);
    expect(find.text('\$5.50'), findsOneWidget);
    expect(find.text('2 sales'), findsOneWidget);
    expect(find.text('ITEMS SOLD'), findsOneWidget);
    expect(find.text('3'), findsNWidgets(2));
    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('Lays Chips'), findsOneWidget);
  });

  testWidgets('RevenueListScreen shows empty state when there are no sales',
      (tester) async {
    final inventory = InventoryService();
    final sales = SalesService(inventory);

    await tester.pumpWidget(
      MaterialApp(
        home: RevenueListScreen(inventory: inventory, sales: sales),
      ),
    );

    expect(find.text('\$0.00'), findsNWidgets(2));
    expect(find.text('0 sales'), findsOneWidget);
    expect(find.text('No sales recorded on this day'), findsOneWidget);
  });
}
