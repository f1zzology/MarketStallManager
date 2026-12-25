import 'package:material_ui/material_ui.dart';

import '../model/stock_item.dart';
import '../service/inventory_service.dart';
import 'shared/app_text_field.dart';
import 'shared/error_banner.dart';

const Color _navy = Color(0xFF0C1E40);
const Color _ink = Color(0xFF111827);
const Color _muted = Color(0xFF6B7280);
const Color _border = Color.fromARGB(255, 0, 0, 0);
const Color _coral = Color(0xFFE5484D);
const Color _green = Color(0xFF16A34A);

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({
    super.key,
    required this.inventory,
    this.onChanged,
  });

  final InventoryService inventory;
  final VoidCallback? onChanged;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  String _errorMessage = '';

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _clearError(String value) {
    setState(() {
      _errorMessage = '';
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final capacity = int.tryParse(_capacityController.text.trim());

    if (name.isEmpty) {
      setState(() {
        _errorMessage = 'Product name must not be empty';
      });
      return;
    }
    if (price == null) {
      setState(() {
        _errorMessage = 'Product price must be greater than zero';
      });
      return;
    }
    if (capacity == null) {
      setState(() {
        _errorMessage = 'Shelf capacity must be greater than zero';
      });
      return;
    }

    try {
      widget.inventory.addProduct(
        name: name,
        price: price,
        shelfCapacity: capacity,
      );
      widget.onChanged?.call();
      Navigator.of(context).pop(true);
    } catch (error) {
      String message = error.toString();
      if (message.startsWith('Exception: ')) {
        message = message.substring('Exception: '.length);
      }
      setState(() {
        _errorMessage = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final capacity = int.tryParse(_capacityController.text.trim());
    bool hasCapacity = false;
    String warningText = 'Enter shelf capacity to see the low-stock warning';

    if (capacity != null && capacity > 0) {
      hasCapacity = true;
      final threshold = StockItem(capacity).lowStockThreshold;
      warningText = 'Low-stock warning: $threshold units or fewer';
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
        title: const Text('Add product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != '')
              ErrorBanner(message: _errorMessage),
            if (_errorMessage != '')
              const SizedBox(height: 16),
            const Text(
              'PRODUCT NAME',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: _muted,
              ),
            ),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Product name',
              controller: _nameController,
              onChanged: _clearError,
            ),
            const SizedBox(height: 16),
            const Text(
              'PRICE (\$)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: _muted,
              ),
            ),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Price',
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: _clearError,
            ),
            const SizedBox(height: 16),
            const Text(
              'SHELF CAPACITY',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: _muted,
              ),
            ),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Shelf capacity',
              controller: _capacityController,
              keyboardType: TextInputType.number,
              onChanged: _clearError,
            ),
            const SizedBox(height: 4),
            const Text(
              'How many units fit on the shelf',
              style: TextStyle(fontSize: 12, color: _muted),
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: hasCapacity
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFFFF7F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        warningText,
                        style: TextStyle(
                          color: hasCapacity ? _green : _coral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (hasCapacity)
                        const SizedBox(height: 4),
                      if (hasCapacity)
                        const Text(
                          'Calculated as 30% of shelf capacity',
                          style: TextStyle(fontSize: 12, color: _muted),
                        ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _DashedBorderPainter(
                        color: hasCapacity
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
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _navy,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Save'),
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
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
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
