import 'package:uuid/uuid.dart';

import '../model/product.dart';
import '../model/restock.dart';
import '../model/stock_item.dart';

class InventoryService {
  final List<Product> _products = [];
  final Uuid _uuid = const Uuid();

  List<Product> get products => List.unmodifiable(_products);

  Product addProduct({
    required String name,
    required double price,
    required int shelfCapacity,
    int lowStockPercentage = 30,
  }) {
    if (name.trim().isEmpty) {
      throw Exception('Product name must not be empty');
    }
    if (!price.isFinite || price <= 0) {
      throw Exception('Product price must be greater than zero');
    }
    int priceInCents = centsFromDollars(price);
    if (priceInCents <= 0) {
      throw Exception('Product price must be at least one cent');
    }
    if (shelfCapacity <= 0) {
      throw Exception('Shelf capacity must be greater than zero');
    }
    if (lowStockPercentage < 0 || lowStockPercentage > 100) {
      throw Exception('Low-stock percentage must be between 0 and 100');
    }
    if (findByName(name) != null) {
      throw Exception('A product named "$name" already exists');
    }

    String id = _uuid.v4();
    Product product = Product(
      id,
      _cleanName(name),
      priceInCents,
      StockItem(shelfCapacity, lowStockPercentage: lowStockPercentage),
    );
    _products.add(product);
    return product;
  }

  Product changePrice({required String productId, required double newPrice}) {
    if (!newPrice.isFinite || newPrice <= 0) {
      throw Exception('Product price must be greater than zero');
    }
    int newPriceInCents = centsFromDollars(newPrice);
    if (newPriceInCents <= 0) {
      throw Exception('Product price must be at least one cent');
    }
    int index = indexOf(productId);
    Product oldProduct = _products[index];
    Product newProduct = oldProduct.withPrice(newPriceInCents);
    _products[index] = newProduct;
    return newProduct;
  }

  Product changeName({required String productId, required String newName}) {
    if (newName.trim().isEmpty) {
      throw Exception('Product name must not be empty');
    }
    final duplicate = findByName(newName);
    if (duplicate != null && duplicate.id != productId) {
      throw Exception('A product named "$newName" already exists');
    }
    final index = indexOf(productId);
    final newProduct = _products[index].withName(_cleanName(newName));
    _products[index] = newProduct;
    return newProduct;
  }

  Product changeLowStockPercentage({
    required String productId,
    required int lowStockPercentage,
  }) {
    if (lowStockPercentage < 0 || lowStockPercentage > 100) {
      throw Exception('Low-stock percentage must be between 0 and 100');
    }
    final index = indexOf(productId);
    final oldProduct = _products[index];
    final newProduct = oldProduct.withStock(
      oldProduct.stock.withLowStockPercentage(lowStockPercentage),
    );
    _products[index] = newProduct;
    return newProduct;
  }

  Restock restock({
    required String productId,
    required int quantity,
    required DateTime day,
  }) {
    if (quantity <= 0) {
      throw Exception('Restock quantity must be greater than zero');
    }
    int index = indexOf(productId);
    Product oldProduct = _products[index];
    int newQuantity = oldProduct.stock.quantity + quantity;
    if (newQuantity > oldProduct.stock.capacity) {
      throw Exception('Restocking would exceed shelf capacity of '
          '${oldProduct.stock.capacity} for "${oldProduct.name}"');
    }
    Restock restock = Restock(day, quantity);

    Product newProduct = oldProduct
        .withStock(oldProduct.stock.withQuantity(newQuantity))
        .withRestock(restock);
    _products[index] = newProduct;
    return restock;
  }

  Product takeFromStock({required String productId, required int quantity}) {
    if (quantity <= 0) {
      throw Exception('Quantity must be greater than zero');
    }
    int index = indexOf(productId);
    Product oldProduct = _products[index];
    if (quantity > oldProduct.stock.quantity) {
      throw Exception('Not enough stock for "${oldProduct.name}": '
          '$quantity requested, ${oldProduct.stock.quantity} on hand');
    }

    int newQuantity = oldProduct.stock.quantity - quantity;
    Product newProduct =
        oldProduct.withStock(oldProduct.stock.withQuantity(newQuantity));
    _products[index] = newProduct;
    return newProduct;
  }

  Product deleteProduct({required String productId}) {
    int index = indexOf(productId);
    return _products.removeAt(index);
  }

  List<Product> lowStockProducts() {
    List<Product> result = [];
    for (Product product in _products) {
      if (product.stock.isLowStock) {
        result.add(product);
      }
    }
    return result;
  }

  Product? findById(String productId) {
    for (Product product in _products) {
      if (product.id == productId) {
        return product;
      }
    }
    return null;
  }

  Product? findByName(String name) {
    String wanted = _cleanName(name).toLowerCase();
    for (Product product in _products) {
      if (_cleanName(product.name).toLowerCase() == wanted) {
        return product;
      }
    }
    return null;
  }

  String _cleanName(String name) => name.trim().replaceAll(RegExp(r'\s+'), ' ');

  int indexOf(String productId) {
    for (int i = 0; i < _products.length; i++) {
      if (_products[i].id == productId) {
        return i;
      }
    }
    throw Exception('Product with id "$productId" not found');
  }
}
