import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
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
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _thresholdController = TextEditingController();
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final index = widget.inventory.products.indexWhere(
      (product) => product.id == widget.product.id,
    );
    _idController.text = 'P${index + 1}';
    _nameController.text = widget.product.name;
    _priceController.text = formatCents(widget.product.priceInCents);
    _thresholdController.text = '${widget.product.stock.lowStockPercentage}';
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

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: Colors.black54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final validationError = _validationError;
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
        title: const Text('Edit Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (validationError != null) ErrorBanner(message: validationError),
            if (validationError != null) const SizedBox(height: 16),
            _fieldLabel('PRODUCT ID'),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Product ID',
              controller: _idController,
              isEnabled: false,
            ),
            const SizedBox(height: 16),
            _fieldLabel('PRODUCT NAME'),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Product name',
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            _fieldLabel('PRICE (\$)'),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Price',
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            _fieldLabel('LOW STOCK (%)'),
            const SizedBox(height: 6),
            AppTextField(
              label: 'Low stock percentage',
              controller: _thresholdController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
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
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black),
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
