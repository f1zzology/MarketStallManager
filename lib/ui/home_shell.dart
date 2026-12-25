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
  State<HomeShell> createState() {
    return _HomeShellState();
  }
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedIndex == 1) {
      return RevenueListScreen(
        inventory: widget.inventory,
        sales: widget.sales,
        onProducts: () {
          _goToTab(0);
        },
        onLowStock: () {
          _goToTab(2);
        },
      );
    }

    if (_selectedIndex == 2) {
      return LowStockScreen(
        inventory: widget.inventory,
        sales: widget.sales,
        onProducts: () {
          _goToTab(0);
        },
        onRevenue: () {
          _goToTab(1);
        },
      );
    }

    return ProductListScreen(
      inventory: widget.inventory,
      sales: widget.sales,
      onRevenue: () {
        _goToTab(1);
      },
      onLowStock: () {
        _goToTab(2);
      },
    );
  }
}
