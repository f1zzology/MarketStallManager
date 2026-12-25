import 'package:market_stall_manager/service/sales_service.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/ui/product_list_screen.dart';
import 'package:market_stall_manager/ui/revenue_list_screen.dart';
import 'package:market_stall_manager/ui/low_stock_screen.dart';

import 'store/seed_data.dart';

void main() {
  final inventory = seedInventory();
  final sales = SalesService(inventory);
  seedSales(sales);
  runApp(MarketStallManagerApp(inventory: inventory, sales: sales));
}

class MarketStallManagerApp extends StatefulWidget {
  const MarketStallManagerApp({
    super.key,
    required this.inventory,
    required this.sales,
  });

  final InventoryService inventory;
  final SalesService sales;

  @override
  State<MarketStallManagerApp> createState() => _MarketStallManagerAppState();
}

class _MarketStallManagerAppState extends State<MarketStallManagerApp> {
  int _selectedIndex = 0;

  void _showScreen(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Market Stall Manager',
      home: IndexedStack(
        index: _selectedIndex,
        children: [
          ProductListScreen(
            inventory: widget.inventory,
            sales: widget.sales,
            onRevenue: () => _showScreen(1),
            onLowStock: () => _showScreen(2),
          ),
          RevenueListScreen(
            inventory: widget.inventory,
            sales: widget.sales,
            onProducts: () => _showScreen(0),
            onLowStock: () => _showScreen(2),
          ),
          LowStockScreen(
            inventory: widget.inventory,
            sales: widget.sales,
            onProducts: () => _showScreen(0),
            onRevenue: () => _showScreen(1),
          ),
        ],
      ),
    );
  }
}
