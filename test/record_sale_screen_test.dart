import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/ui/record_sale_screen.dart';

void main() {
  testWidgets('empty inventory shows a message instead of crashing',
      (tester) async {
    final inventory = InventoryService();
    final sales = SalesService(inventory);

    await tester.pumpWidget(
      MaterialApp(
        home: RecordSaleScreen(sales: sales),
      ),
    );

    expect(find.text('No products to sell yet'), findsOneWidget);
    expect(
      find.text('Add a product before recording a sale.'),
      findsOneWidget,
    );
    expect(find.text('Back'), findsOneWidget);
  });
}
