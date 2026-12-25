import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/ui/home_shell.dart';
import 'package:material_ui/material_ui.dart';

import 'store/seed_data.dart';

void main() {
  InventoryService inventory = seedInventory();
  SalesService sales = SalesService(inventory);
  seedSales(sales);

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Market Stall Manager',
      home: HomeShell(
        inventory: inventory,
        sales: sales,
      ),
    ),
  );
}
