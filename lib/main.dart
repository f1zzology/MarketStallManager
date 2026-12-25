import 'package:market_stall_manager/service/sales_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/ui/product_list_screen.dart';
import 'package:market_stall_manager/ui/revenue_list_screen.dart';
import 'package:market_stall_manager/ui/low_stock_screen.dart';

import 'store/seed_data.dart';

void main() {
  runApp(const MarketStallManagerApp());
}

class MarketStallManagerApp extends StatefulWidget {
  const MarketStallManagerApp({super.key});

  @override
  State<MarketStallManagerApp> createState() => _MarketStallManagerAppState();
}

class _MarketStallManagerAppState extends State<MarketStallManagerApp> {
  late final inventory = seedInventory();
  late final SalesService sales = SalesService(inventory);
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    seedSales(sales);
  }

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
            inventory: inventory,
            sales: sales,
            onRevenue: () => _showScreen(1),
            onLowStock: () => _showScreen(2),
          ),
          RevenueListScreen(
            inventory: inventory,
            sales: sales,
            onProducts: () => _showScreen(0),
            onLowStock: () => _showScreen(2),
          ),
          LowStockScreen(
            inventory: inventory,
            sales: sales,
            onProducts: () => _showScreen(0),
            onRevenue: () => _showScreen(1),
          ),
        ],
      ),
    );
  }
}
