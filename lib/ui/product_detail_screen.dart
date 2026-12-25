import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../model/restock.dart';
import '../service/inventory_service.dart';
import 'edit_product_screen.dart';
import 'restock_screen.dart';
import 'shared/app_date_button.dart';
import 'shared/app_section_header.dart';
import 'shared/stock_level_bar.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.inventory,
    required this.productId,
    this.onChanged,
  });

  final InventoryService inventory;
  final String productId;
  final VoidCallback? onChanged;

  @override
  State<ProductDetailScreen> createState() {
    return _ProductDetailScreenState();
  }
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Product? product = widget.inventory.findById(widget.productId);

    if (product == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text('Product')),
        body: const Center(child: Text('Product not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(product.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'id ${product.id}',
              style: const TextStyle(
                fontSize: 10,
                fontFamily: 'monospace',
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppSectionHeader(label: 'SELLING PRICE'),
                        const SizedBox(height: 4),
                        Text(
                          '\$${formatCents(product.priceInCents)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context)
                          .push<bool>(
                        MaterialPageRoute(
                          builder: (_) => EditProductScreen(
                            inventory: widget.inventory,
                            product: product,
                          ),
                        ),
                      )
                          .then((edited) {
                        if (edited == true && mounted) {
                          setState(() {});
                          widget.onChanged?.call();
                        }
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                    ),
                    child: const Text('Change price'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppSectionHeader(label: 'ON SHELF'),
                      const Spacer(),
                      if (product.stock.isLowStock)
                        const Text(
                          'LOW STOCK',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${product.stock.quantity}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'of ${product.stock.capacity} shelf capacity',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StockLevelBar(
                    quantity: product.stock.quantity,
                    capacity: product.stock.capacity,
                    isLow: product.stock.isLowStock,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Warns at ${product.stock.lowStockThreshold} or fewer (${product.stock.lowStockPercentage}%)',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context)
                          .push<bool>(
                        MaterialPageRoute(
                          builder: (_) => RestockScreen(
                            inventory: widget.inventory,
                            productId: product.id,
                          ),
                        ),
                      )
                          .then((restocked) {
                        if (restocked == true && mounted) {
                          setState(() {});
                          widget.onChanged?.call();
                        }
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Restock'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppSectionHeader(
              label: 'RESTOCK HISTORY (${product.restocks.length})',
            ),
            const SizedBox(height: 8),
            if (product.restocks.isEmpty)
              const Text(
                'No restocks yet',
                style: TextStyle(color: Colors.black54),
              ),
            if (product.restocks.isNotEmpty)
              Column(
                children: [
                  for (Restock restock in product.restocks)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(AppDateButton.formatDate(restock.day)),
                          ),
                          Text('+${restock.quantity}'),
                        ],
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context)
                    .push<bool>(
                  MaterialPageRoute(
                    builder: (_) => EditProductScreen(
                      inventory: widget.inventory,
                      product: product,
                    ),
                  ),
                )
                    .then((edited) {
                  if (edited == true && mounted) {
                    setState(() {});
                    widget.onChanged?.call();
                  }
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Edit product'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                final navigator = Navigator.of(context);
                showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete product'),
                    content: Text(
                      'Delete "${product.name}"? This cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style:
                            TextButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ).then((confirmed) {
                  if (confirmed != true) return;
                  if (!mounted) return;
                  widget.inventory.deleteProduct(productId: product.id);
                  widget.onChanged?.call();
                  navigator.pop(true);
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Delete product'),
            ),
          ],
        ),
      ),
    );
  }
}
