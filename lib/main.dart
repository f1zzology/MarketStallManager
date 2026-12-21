import 'package:market_stall_manager/ui/low_stock_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'store/seed_data.dart';
import 'ui/product_list_screen.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Market Stall Manager',
      home: LowStockScreen(inventory: seedInventory(),),
    ),
  );
}
