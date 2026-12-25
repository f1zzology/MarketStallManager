import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../model/restock.dart';
import '../service/inventory_service.dart';
import 'edit_product_screen.dart';
import 'restock_screen.dart';
import 'shared/app_date_button.dart';
import 'shared/app_section_header.dart';
import 'shared/stock_level_bar.dart';

const Color _navy = Color(0xFF0C1E40);
const Color _ink = Color(0xFF111827);
const Color _muted = Color(0xFF6B7280);
const Color _border = Color(0xFF000000);
const Color _coral = Color(0xFFE5484D);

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
        border: Border.all(color: _border),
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
        foregroundColor: _ink,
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
                color: _muted,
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
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      final edited = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => EditProductScreen(
                            inventory: widget.inventory,
                            product: product,
                          ),
                        ),
                      );
                      if (edited == true && mounted) {
                        setState(() {});
                        widget.onChanged?.call();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _border),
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
                            color: _coral,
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
                          color: _ink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'of ${product.stock.capacity} shelf capacity',
                          style: const TextStyle(color: _muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StockLevelBar(
                    quantity: product.stock.quantity,
                    capacity: product.stock.capacity,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Warns at ${product.stock.lowStockThreshold} or fewer (${product.stock.lowStockPercentage}%)',
                    style: const TextStyle(fontSize: 12, color: _muted),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () async {
                      final restocked =
                          await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => RestockScreen(
                            inventory: widget.inventory,
                            productId: product.id,
                          ),
                        ),
                      );
                      if (restocked == true && mounted) {
                        setState(() {});
                        widget.onChanged?.call();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _navy,
                      side: const BorderSide(color: _border),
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
                style: TextStyle(color: _muted),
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
                        border: Border.all(color: _border),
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
              onPressed: () async {
                final edited = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => EditProductScreen(
                      inventory: widget.inventory,
                      product: product,
                    ),
                  ),
                );
                if (edited == true && mounted) {
                  setState(() {});
                  widget.onChanged?.call();
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                side: const BorderSide(color: _border),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Edit product'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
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
                        style: TextButton.styleFrom(foregroundColor: _coral),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  widget.inventory.deleteProduct(productId: product.id);
                  widget.onChanged?.call();
                  Navigator.of(context).pop(true);
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _coral,
                side: const BorderSide(color: Color(0xFFFCA5A5)),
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
