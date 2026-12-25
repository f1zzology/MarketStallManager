import 'package:material_ui/material_ui.dart';

import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import 'low_stock_screen.dart';
import 'product_list_screen.dart';
import 'revenue_list_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.inventory,
    required this.sales,
  });

  final InventoryService inventory;
  final SalesService sales;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _showScreen(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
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
    );
  }
}
