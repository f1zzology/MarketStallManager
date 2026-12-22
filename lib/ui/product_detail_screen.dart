import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../model/restock.dart';
import '../service/inventory_service.dart';
import 'shared/app_button.dart';
import 'shared/app_date_button.dart';
import 'shared/app_outlined_card.dart';
import 'shared/app_section_header.dart';
import 'shared/stock_level_bar.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.inventory,
    required this.productId,
  });

  final InventoryService inventory;
  final String productId;

  @override
  State<ProductDetailScreen> createState() {
    return _ProductDetailScreenState();
  }
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  Widget build(BuildContext context) {
    Product? product = widget.inventory.findById(widget.productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: const Center(child: Text('Product not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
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
            AppOutlinedCard(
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
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppButton(
                    label: 'Change price',
                    variant: AppButtonVariant.destructive,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppOutlinedCard(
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
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Warns at ${product.stock.lowStockThreshold} or fewer (${product.stock.lowStockPercentage}%)',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Restock',
                    variant: AppButtonVariant.outlined,
                    onPressed: () {},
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
            for (Restock restock in product.restocks) ...[
              AppOutlinedCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(AppDateButton.formatDate(restock.day)),
                    ),
                    Text('+${restock.quantity}'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            AppButton(
              label: 'Edit product',
              variant: AppButtonVariant.outlined,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Delete product',
              variant: AppButtonVariant.destructive,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
