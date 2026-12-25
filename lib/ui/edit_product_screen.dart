import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import 'shared/app_section_header.dart';
import 'shared/app_text_field.dart';
import 'shared/error_banner.dart';

class EditProductScreen extends StatefulWidget {
  const EditProductScreen({
    super.key,
    required this.inventory,
    required this.product,
  });

  final InventoryService inventory;
  final Product product;

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _thresholdController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final index = widget.inventory.products.indexWhere(
      (product) => product.id == widget.product.id,
    );
    _idController = TextEditingController(text: 'P${index + 1}');
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(
      text: formatCents(widget.product.priceInCents),
    );
    _thresholdController = TextEditingController(
      text: '${widget.product.stock.lowStockPercentage}',
    );
    _nameController.addListener(_clearError);
    _priceController.addListener(_clearError);
    _thresholdController.addListener(_clearError);
  }

  @override
  void dispose() {
    _nameController.removeListener(_clearError);
    _priceController.removeListener(_clearError);
    _thresholdController.removeListener(_clearError);
    _idController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_validationError != null) {
      setState(() => _validationError = null);
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final threshold = int.tryParse(_thresholdController.text.trim());
    final duplicate = name.isEmpty ? null : widget.inventory.findByName(name);

    if (name.isEmpty) {
      setState(() => _validationError = 'Product name must not be empty');
      return;
    }
    if (duplicate != null && duplicate.id != widget.product.id) {
      setState(() {
        _validationError =
            'A product named "${_nameController.text.trim()}" already exists';
      });
      return;
    }
    if (price == null || !price.isFinite || price <= 0) {
      setState(
          () => _validationError = 'Product price must be greater than zero');
      return;
    }
    if (centsFromDollars(price) <= 0) {
      setState(
          () => _validationError = 'Product price must be at least one cent');
      return;
    }
    if (threshold == null || threshold < 0 || threshold > 100) {
      setState(() {
        _validationError = 'Low-stock percentage must be between 0 and 100';
      });
      return;
    }

    try {
      widget.inventory.changeName(
        productId: widget.product.id,
        newName: name,
      );
      widget.inventory.changePrice(
        productId: widget.product.id,
        newPrice: price,
      );
      widget.inventory.changeLowStockPercentage(
        productId: widget.product.id,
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Edit Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_validationError != null) ...[
              ErrorBanner(message: _validationError!),
              const SizedBox(height: 16),
            ],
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
            const AppSectionHeader(label: 'LOW STOCK (%)'),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Low stock percentage',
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
