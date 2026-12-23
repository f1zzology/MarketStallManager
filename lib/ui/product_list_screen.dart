import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import 'add_product_screen.dart';
import 'product_detail_screen.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_button.dart';
import 'shared/app_text_field.dart';
import 'shared/product_tile.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.inventory,
    this.onRevenue,
    this.onLowStock,
  });

  final InventoryService inventory;
  final VoidCallback? onRevenue;
  final VoidCallback? onLowStock;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = widget.inventory.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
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
                onTap: () async {
                  final changed = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        inventory: widget.inventory,
                        productId: product.id,
                        onChanged: () {
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  );
                  if (changed == true && mounted) {
                    setState(() {});
                  }
                },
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
              onPressed: () async {
                final added = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) =>
                        AddProductScreen(inventory: widget.inventory),
                  ),
                );
                if (added == true && mounted) {
                  setState(() {});
                }
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            widget.onRevenue?.call();
          } else if (index == 2) {
            widget.onLowStock?.call();
          }
        },
      ),
    );
  }
}
