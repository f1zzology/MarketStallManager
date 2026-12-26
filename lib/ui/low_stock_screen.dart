import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import 'add_product_screen.dart';
import 'record_sale_screen.dart';
import 'restock_screen.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_button.dart';
import 'shared/stock_level_bar.dart';

class LowStockScreen extends StatefulWidget {
  const LowStockScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.onProducts,
    this.onRevenue,
  });

  final InventoryService inventory;
  final SalesService sales;
  final VoidCallback? onProducts;
  final VoidCallback? onRevenue;

  @override
  State<LowStockScreen> createState() => _LowStockScreenState();
}

class _LowStockScreenState extends State<LowStockScreen> {
  void _openRestock(Product product) {
    Navigator.of(context)
        .push<bool>(
      MaterialPageRoute(
        builder: (_) => RestockScreen(
          inventory: widget.inventory,
          productId: product.id,
        ),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openAddProduct() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddProductScreen(
          inventory: widget.inventory,
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openRecordSale() {
    Navigator.of(context)
        .push<DateTime>(
      MaterialPageRoute(
        builder: (_) => RecordSaleScreen(
          sales: widget.sales,
          onSaleConfirmed: widget.onRevenue,
        ),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Product> lowProducts = widget.inventory.lowStockProducts();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Low stock'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${lowProducts.length} products are at or below the stock warning',
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'NEED RESTOCK',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            for (Product product in lowProducts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: const BorderSide(color: Colors.grey),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${product.stock.quantity} of ${product.stock.capacity} · ${((product.stock.quantity * 100) / product.stock.capacity).round()}% · warns at ${product.stock.lowStockThreshold}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StockLevelBar(
                                quantity: product.stock.quantity,
                                capacity: product.stock.capacity,
                                isLow: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppButton(
                          label: 'Restock',
                          variant: AppButtonVariant.outlined,
                          onPressed: () => _openRestock(product),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        lowStockCount: lowProducts.length,
        onAddProduct: _openAddProduct,
        onSell: _openRecordSale,
        onTap: (index) {
          if (index == 0) {
            widget.onProducts?.call();
          } else if (index == 1) {
            widget.onRevenue?.call();
          }
        },
      ),
    );
  }
}
