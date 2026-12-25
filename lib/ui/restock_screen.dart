import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import 'shared/app_button.dart';
import 'shared/app_outlined_card.dart';
import 'shared/app_section_header.dart';
import 'shared/app_text_field.dart';
import 'shared/error_banner.dart';

class RestockScreen extends StatefulWidget {
  const RestockScreen({
    super.key,
    required this.inventory,
    required this.productId,
  });

  final InventoryService inventory;
  final String productId;

  @override
  State<RestockScreen> createState() {
    return _RestockScreenState();
  }
}

class _RestockScreenState extends State<RestockScreen> {
  final TextEditingController _quantityController = TextEditingController();
  String _errorMessage = '';

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _setQuantity(int quantity) {
    _quantityController.text = '$quantity';
    setState(() {
      _errorMessage = '';
    });
  }

  void _confirmRestock(Product product) {
    final quantity = int.tryParse(_quantityController.text.trim());

    if (quantity == null || quantity <= 0) {
      setState(() {
        _errorMessage = 'Restock quantity must be greater than zero';
      });
      return;
    }

    final maxQuantity = product.stock.capacity - product.stock.quantity;
    if (quantity > maxQuantity) {
      setState(() {
        _errorMessage = 'Restocking would exceed shelf capacity of '
            '${product.stock.capacity} for "${product.name}"';
      });
      return;
    }

    widget.inventory.restock(
      productId: product.id,
      quantity: quantity,
      day: DateTime.now(),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.inventory.findById(widget.productId);

    if (product == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          title: const Text('Restock'),
        ),
        body: const Center(child: Text('Product not found')),
      );
    }

    final currentQuantity = product.stock.quantity;
    final capacity = product.stock.capacity;
    final remaining = capacity - currentQuantity;
    final enteredQuantity = int.tryParse(_quantityController.text.trim());

    int newQuantity = currentQuantity;
    String previewLine = 'Enter a quantity to preview the new stock';
    String previewStatus = '';
    Color statusColor = Colors.green;

    if (enteredQuantity != null && enteredQuantity > 0) {
      newQuantity = currentQuantity + enteredQuantity;
      previewLine =
          ' $newQuantity of $capacity';
      if (newQuantity > capacity) {
        previewStatus = 'Over capacity by ${newQuantity - capacity}';
        statusColor = Colors.red;
      } else {
        previewStatus = 'Fits shelf';
      }
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Restock'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppOutlinedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$currentQuantity of $capacity on shelf',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'warns at ${product.stock.lowStockThreshold}',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_errorMessage != '') ErrorBanner(message: _errorMessage),
            if (_errorMessage != '') const SizedBox(height: 12),
            AppTextField(
              label: 'Quantity received',
              controller: _quantityController,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                setState(() {
                  _errorMessage = '';
                });
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '+12',
                    variant: AppButtonVariant.outlined,
                    onPressed: () {
                      _setQuantity(12);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'fill shelf',
                    variant: AppButtonVariant.outlined,
                    isEnabled: remaining > 0,
                    onPressed: () {
                      _setQuantity(remaining);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '+24',
                    variant: AppButtonVariant.outlined,
                    onPressed: () {
                      _setQuantity(24);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppOutlinedCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppSectionHeader(label: 'NEW STOCK'),
                  const SizedBox(height: 4),
                  Text(previewLine),
                  if (previewStatus != '')
                    Text(
                      previewStatus,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Confirm restock',
              onPressed: () {
                _confirmRestock(product);
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.secondary,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
