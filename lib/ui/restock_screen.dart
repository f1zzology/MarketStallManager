import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import 'shared/app_date_button.dart';
import 'shared/app_outlined_card.dart';
import 'shared/app_section_header.dart';
import 'shared/app_text_field.dart';
import 'shared/error_banner.dart';

const Color _navy = Color(0xFF0C1E40);
const Color _ink = Color(0xFF111827);
const Color _muted = Color(0xFF6B7280);
const Color _border = Color(0xFF000000);
const Color _coral = Color(0xFFE5484D);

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
        appBar: AppBar(title: const Text('Restock')),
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
    Color statusColor = _muted;

    if (enteredQuantity != null && enteredQuantity > 0) {
      newQuantity = currentQuantity + enteredQuantity;
      previewLine =
          '$currentQuantity + $enteredQuantity = $newQuantity of $capacity';
      if (newQuantity > capacity) {
        previewStatus = 'Over capacity by ${newQuantity - capacity}';
        statusColor = _coral;
      } else {
        previewStatus = 'Fits shelf';
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
        title: const Text('Restock'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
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
                    style: const TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'warns at ${product.stock.lowStockThreshold}',
                    style: const TextStyle(color: _muted),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _setQuantity(12);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _border),
                    ),
                    child: const Text('+12'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: remaining > 0
                      ? OutlinedButton(
                          onPressed: () {
                            _setQuantity(remaining);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _ink,
                            side: const BorderSide(color: _border),
                          ),
                          child: const Text('fill shelf'),
                        )
                      : const OutlinedButton(
                          onPressed: null,
                          child: Text('fill shelf'),
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _setQuantity(24);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _border),
                    ),
                    child: const Text('+24'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'DELIVERY DATE'),
            const SizedBox(height: 8),
            AppOutlinedCard(
              child: Text(
                'Today, ${AppDateButton.formatDate(DateTime.now())}',
              ),
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: previewStatus == ''
                        ? Colors.white
                        : const Color(0xFFFFF7F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NEW STOCK',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        previewLine,
                        style: const TextStyle(color: _ink),
                      ),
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
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _DashedBorderPainter(
                        color: previewStatus == ''
                            ? const Color(0xFF86EFAC)
                            : _coral,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _confirmRestock(product);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _navy,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Confirm restock'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                side: const BorderSide(color: _border),
                minimumSize: const Size.fromHeight(48),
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

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + 5).clamp(0, metric.length);
        canvas.drawPath(
          metric.extractPath(distance, end.toDouble()),
          paint,
        );
        distance += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
