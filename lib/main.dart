import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/ui/revenue_list_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'store/seed_data.dart';

void main() {
  final inventory = seedInventory();
  final sales = SalesService(inventory);
  seedSales(sales);
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Market Stall Manager',
      home: RevenueListScreen(inventory: inventory, sales: sales),
    ),
  );
}
