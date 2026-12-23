import 'package:material_ui/material_ui.dart';

import '../model/stock_item.dart';
import '../service/inventory_service.dart';
import 'shared/app_button.dart';
import 'shared/app_outlined_card.dart';
import 'shared/app_section_header.dart';
import 'shared/app_text_field.dart';
import 'shared/error_banner.dart';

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
      appBar: AppBar(title: const Text('Add product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != '')
              ErrorBanner(message: _errorMessage),
            if (_errorMessage != '')
              const SizedBox(height: 16),
            const AppSectionHeader(label: 'PRODUCT NAME'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Product name',
              controller: _nameController,
              onChanged: _clearError,
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'PRICE (\$)'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Price',
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: _clearError,
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'SHELF CAPACITY'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Shelf capacity',
              controller: _capacityController,
              keyboardType: TextInputType.number,
              onChanged: _clearError,
            ),
            const SizedBox(height: 4),
            const Text(
              'How many units fit on the shelf',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            AppOutlinedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(warningText),
                  if (hasCapacity)
                    const SizedBox(height: 4),
                  if (hasCapacity)
                    const Text(
                      'Calculated as 30% of shelf capacity',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Save',
              onPressed: _save,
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
