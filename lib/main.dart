import 'package:market_stall_manager/service/sales_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/ui/product_list_screen.dart';

import 'store/seed_data.dart';

void main() {
  final inventory = seedInventory();
  final sales = SalesService(inventory);
  seedSales(sales);
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Market Stall Manager',
      home: ProductListScreen(inventory: inventory),
    ),
  );
}
