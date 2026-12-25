import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/sales_service.dart';
import 'shared/app_date_button.dart';
import 'shared/app_section_header.dart';

class RecordSaleScreen extends StatefulWidget {
  const RecordSaleScreen({
    super.key,
    required this.sales,
  });

  final SalesService sales;

  @override
  State<RecordSaleScreen> createState() => _RecordSaleScreenState();
}

class _RecordSaleScreenState extends State<RecordSaleScreen> {
  Product? _selectedProduct;
  final TextEditingController quantityController =
      TextEditingController(text: '1');
  DateTime saleDate = DateTime.now();

  Product get selectedProduct {
    return _selectedProduct ?? widget.sales.inventory.products.first;
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  int get quantity => int.tryParse(quantityController.text) ?? 0;

  String _formatMoney(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

  String _displayName(String name) {
    if (name == 'Coca-Cola Can') return 'Coke';
    if (name == 'Lays Chips') return 'Chips';
    return name;
  }

  void _pickDate() {
    showDatePicker(
      context: context,
      initialDate: saleDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    ).then((picked) {
      if (picked != null && mounted) {
        setState(() => saleDate = picked);
      }
    });
  }

  void _changeQuantity(int change) {
    final next = (quantity + change).clamp(0, 999999);
    quantityController.text = '$next';
    setState(() {});
  }

  void _confirmSale() {
    if (quantity <= 0 || quantity > selectedProduct.stock.quantity) return;

    try {
      final now = DateTime.now();
      widget.sales.sell(
        productId: selectedProduct.id,
        quantity: quantity,
        day: DateTime(
          saleDate.year,
          saleDate.month,
          saleDate.day,
          now.hour,
          now.minute,
        ),
      );
      Navigator.of(context).pop(saleDate);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.sales.inventory.products;

    if (products.isEmpty) {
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
          title: const Text('Record Sale'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'No products to sell yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Add a product before recording a sale.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black),
                  ),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final stock = selectedProduct.stock.quantity;
    final hasStockError = quantity > stock;
    final totalCents = quantity * selectedProduct.priceInCents;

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
        title: const Text('Record Sale'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSectionHeader(label: 'PRODUCT'),
            const SizedBox(height: 8),
            DropdownButtonFormField<Product>(
              initialValue: selectedProduct,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final product in products)
                  DropdownMenuItem(
                    value: product,
                    child: Text(_displayName(product.name)),
                  ),
              ],
              onChanged: (product) {
                if (product != null) {
                  setState(() {
                    _selectedProduct = product;
                    quantityController.text = '1';
                  });
                }
              },
            ),
            const SizedBox(height: 8),
            Text(
              'In stock: ${selectedProduct.stock.quantity} - ${_formatMoney(selectedProduct.priceInCents)} each',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'QUANTITY'),
            const SizedBox(height: 8),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (hasStockError) const SizedBox(height: 8),
            if (hasStockError)
              Text(
                'Not enough stock for "${_displayName(selectedProduct.name)}". '
                '$quantity requested, $stock on hand.',
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _changeQuantity(-1),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(78, 56),
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black),
                  ),
                  child: const Text('-'),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  onPressed: () => _changeQuantity(1),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(78, 56),
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black),
                  ),
                  child: const Text('+'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'SALE DATE'),
            const SizedBox(height: 8),
            AppDateButton(
              date: saleDate,
              onPressed: _pickDate,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.black54,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _formatMoney(quantity > 0 ? totalCents : 0),
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      if (quantity > 0)
                        Text(
                          '$quantity x ${_formatMoney(selectedProduct.priceInCents)}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: quantity > 0 && !hasStockError ? _confirmSale : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Confirm sale'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black),
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
