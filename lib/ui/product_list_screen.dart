import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_button.dart';
import 'shared/app_text_field.dart';
import 'shared/product_tile.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key, required this.inventory});

  final InventoryService inventory;

  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = inventory.products;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: AppButton(
              label: 'Sell',
              variant: AppButtonVariant.outlined,
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppTextField(
              label: 'Search products',
              prefixIcon: Icons.search,
            ),
            const SizedBox(height: 16),
            Text(
              'ALL PRODUCTS (${allProduct.length})',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            for (Product product in allProduct) ...[
              ProductTile(
                name: product.name,
                priceInCents: product.priceInCents,
                quantity: product.stock.quantity,
                capacity: product.stock.capacity,
                isLowStock: product.stock.isLowStock,
                onTap: () {},
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            const Text(
              'Tap a product to open its detail screen',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: '+  Add product',
              variant: AppButtonVariant.outlined,
              onPressed: () {},
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTap: (_) {},
      ),
    );
  }
}
