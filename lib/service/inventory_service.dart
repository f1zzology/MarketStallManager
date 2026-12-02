import '../model/product.dart';
import '../model/restock.dart';
import '../model/stock_item.dart';

class InventoryService {
  final List<Product> _products = [];

  List<Product> get products => _products;

  Product addProduct({
    required String id,
    required String name,
    required double price,
    required int lowStockThreshold,
  }) {
    if (id.trim().isEmpty) {
      throw Exception('Product id must not be empty');
    }
    if (name.trim().isEmpty) {
      throw Exception('Product name must not be empty');
    }
    if (price <= 0) {
      throw Exception('Product price must be greater than zero');
    }
    if (lowStockThreshold < 0) {
      throw Exception('Low-stock threshold must not be negative');
    }
    if (findById(id) != null) {
      throw Exception('Product with id "$id" already exists');
    }
    if (findByName(name) != null) {
      throw Exception('A product named "$name" already exists');
    }

    Product product =
        Product(id, name.trim(), price, StockItem(lowStockThreshold));
    _products.add(product);
    return product;
  }

  Product changePrice({required String productId, required double newPrice}) {
    if (newPrice <= 0) {
      throw Exception('Product price must be greater than zero');
    }
    int index = indexOf(productId);
    Product oldProduct = _products[index];
    Product newProduct = oldProduct.withPrice(newPrice);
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
    Restock restock = Restock(day, quantity);

    int newQuantity = oldProduct.stock.quantity + quantity;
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
    String wanted = name.trim().toLowerCase();
    for (Product product in _products) {
      if (product.name.toLowerCase() == wanted) {
        return product;
      }
    }
    return null;
  }

  int indexOf(String productId) {
    for (int i = 0; i < _products.length; i++) {
      if (_products[i].id == productId) {
        return i;
      }
    }
    throw Exception('Product with id "$productId" not found');
  }
}
