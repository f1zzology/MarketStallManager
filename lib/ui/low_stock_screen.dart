import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_button.dart';
import 'shared/stock_level_bar.dart';

class LowStockScreen extends StatelessWidget {
  const LowStockScreen({super.key, required this.inventory});

  final InventoryService inventory;

  @override
  Widget build(BuildContext context) {
    List<Product> lowProducts = inventory.lowStockProducts();

    return Scaffold(
      appBar: AppBar(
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
            for (Product product in lowProducts) ...[
              Card(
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
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'Restock',
                        variant: AppButtonVariant.outlined,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTap: (_) {},
      ),
    );
  }
}
