import 'package:uuid/uuid.dart';

import '../model/product.dart';
import '../model/restock.dart';
import '../model/stock_item.dart';

class InventoryService {
  final List<Product> _products = [];
  final Uuid _uuid = const Uuid();

  List<Product> get products => _products;

  Product addProduct({
    required String name,
    num? price,
    int? priceCents,
    required int shelfCapacity,
    int lowStockPercentage = 30,
  }) {
    if (name.trim().isEmpty) {
      throw Exception('Product name must not be empty');
    }
    if ((price == null && priceCents == null) ||
        (price != null && priceCents != null)) {
      throw Exception('Provide exactly one of price or priceCents');
    }
    num moneyValue = priceCents ?? price!;
    int cents;
    try {
      cents = moneyValue is int
          ? (priceCents != null ? moneyValue : centsFromMoney(moneyValue))
          : centsFromMoney(moneyValue);
    } catch (_) {
      throw Exception('Product price must be greater than zero');
    }
    if (cents <= 0) {
      throw Exception('Product price must be greater than zero');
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
      cents,
      StockItem(shelfCapacity, lowStockPercentage: lowStockPercentage),
    );
    _products.add(product);
    return product;
  }

  Product changePrice({
    required String productId,
    num? newPrice,
    int? newPriceCents,
  }) {
    if ((newPrice == null && newPriceCents == null) ||
        (newPrice != null && newPriceCents != null)) {
      throw Exception('Provide exactly one of newPrice or newPriceCents');
    }
    num moneyValue = newPriceCents ?? newPrice!;
    int cents;
    try {
      cents = moneyValue is int
          ? (newPriceCents != null ? moneyValue : centsFromMoney(moneyValue))
          : centsFromMoney(moneyValue);
    } catch (_) {
      throw Exception('Product price must be greater than zero');
    }
    if (cents <= 0) {
      throw Exception('Product price must be greater than zero');
    }
    int index = indexOf(productId);
    Product oldProduct = _products[index];
    Product newProduct = oldProduct.withPrice(cents);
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
