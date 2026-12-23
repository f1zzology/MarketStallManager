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
  State<ProductListScreen> createState() {
    return _ProductListScreenState();
  }
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _searchText = '';

  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = widget.inventory.products;
    String query = _searchText.trim().toLowerCase();

    List<Product> shownProducts = [];
    for (Product product in allProduct) {
      if (query == '' || product.name.toLowerCase().contains(query)) {
        shownProducts.add(product);
      }
    }

    String heading = 'ALL PRODUCTS (${shownProducts.length})';
    if (query != '') {
      heading = 'SEARCH RESULTS (${shownProducts.length})';
    }

    List<Widget> productTiles = [];
    for (Product product in shownProducts) {
      productTiles.add(
        ProductTile(
          name: product.name,
          priceInCents: product.priceInCents,
          quantity: product.stock.quantity,
          capacity: product.stock.capacity,
          isLowStock: product.stock.isLowStock,
          onTap: () {
            Navigator.of(context).push(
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
          },
        ),
      );
      productTiles.add(const SizedBox(height: 8));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Search products',
              prefixIcon: Icons.search,
              onChanged: (value) {
                setState(() {
                  _searchText = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Text(
              heading,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            if (shownProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No products found'),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: productTiles,
              ),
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
              onPressed: () {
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
