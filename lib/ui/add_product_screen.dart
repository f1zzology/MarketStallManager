import 'package:material_ui/material_ui.dart';

import '../service/inventory_service.dart';
import 'shared/app_section_header.dart';
import 'shared/app_text_field.dart';
import 'shared/error_banner.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, required this.inventory});

  final InventoryService inventory;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _idController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Coke');
    _priceController = TextEditingController(text: '1.50');
    _thresholdController = TextEditingController(text: '5');
    _idController =
        TextEditingController(text: 'P${widget.inventory.products.length + 1}');
    _nameController.addListener(_handleNameChanged);
    _priceController.addListener(_handleFieldChanged);
    _thresholdController.addListener(_handleFieldChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleNameChanged);
    _priceController.removeListener(_handleFieldChanged);
    _thresholdController.removeListener(_handleFieldChanged);
    _nameController.dispose();
    _priceController.dispose();
    _thresholdController.dispose();
    _idController.dispose();
    super.dispose();
  }

  void _handleNameChanged() {
    if (!mounted) return;
    setState(() => _validationError = null);
  }

  void _handleFieldChanged() {
    if (!mounted) return;
    setState(() => _validationError = null);
  }

  bool get _nameExists {
    final name = _nameController.text.trim();
    if (name.isEmpty) return false;
    return widget.inventory.findByName(name) != null;
  }

  String? _validationError;

  void _save() {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final threshold = int.tryParse(_thresholdController.text.trim());

    if (_nameExists) {
      setState(() {
        _validationError =
            'A product named "${_nameController.text.trim()}" already exists';
      });
      return;
    }
    if (name.isEmpty) {
      setState(() => _validationError = 'Product name must not be empty');
      return;
    }
    if (price == null || !price.isFinite || price <= 0) {
      setState(
          () => _validationError = 'Product price must be greater than zero');
      return;
    }
    if (threshold == null || threshold < 0 || threshold > 100) {
      setState(() {
        _validationError = 'Low-stock percentage must be between 0 and 100';
      });
      return;
    }

    try {
      widget.inventory.addProduct(
        name: name,
        price: price,
        shelfCapacity: 100,
        lowStockPercentage: threshold,
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      setState(() => _validationError = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_nameExists)
              ErrorBanner(
                message:
                    '* A product named "${_nameController.text.trim()}" already exists',
              )
            else if (_validationError != null)
              ErrorBanner(message: _validationError!),
            if (_nameExists || _validationError != null)
              const SizedBox(height: 16),
            const AppSectionHeader(label: 'PRODUCT ID'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Product ID',
              controller: _idController,
              isEnabled: false,
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'PRODUCT NAME'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Product name',
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'PRICE (\$)'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Price',
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(label: 'LOW STOCK THRESHOLD'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Low stock threshold',
              controller: _thresholdController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              child: const Text('Save'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
