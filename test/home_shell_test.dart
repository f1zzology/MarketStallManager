import 'package:flutter_test/flutter_test.dart';
import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/home_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('HomeShell switches between Products, Low stock and Revenue tabs',
      (tester) async {
    final inventory = seedInventory();
    final sales = SalesService(inventory);
    seedSales(sales);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeShell(inventory: inventory, sales: sales),
      ),
    );

    expect(find.text('ALL PRODUCTS (3)'), findsOneWidget);

    await tester.tap(find.text('Low stock').first);
    await tester.pump();
    expect(find.text('NEED RESTOCK'), findsOneWidget);

    await tester.tap(find.text('Revenue').first);
    await tester.pump();
    expect(find.text('Daily Sales'), findsOneWidget);

    await tester.tap(find.text('Products').first);
    await tester.pump();
    expect(find.text('ALL PRODUCTS (3)'), findsOneWidget);
  });
}
