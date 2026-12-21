import 'package:material_ui/material_ui.dart';

import 'store/seed_data.dart';
import 'ui/product_list_screen.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Market Stall Manager',
      home: ProductListScreen(inventory: seedInventory()),
    ),
  );
}
