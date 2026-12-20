import '../model/product.dart';
import '../model/restock.dart';
import '../model/sale_record.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';

class AppStore {
  final InventoryService _inventory = InventoryService();
  late final SalesService _sales = SalesService(_inventory);

  List<Product> get products {
    return _inventory.products;
  }

  Product? product(String productId) {
    return _inventory.findById(productId);
  }

  List<String> get lowStockIds {
    List<String> ids = [];
    for (Product product in _inventory.lowStockProducts()) {
      ids.add(product.id);
    }
    return ids;
  }

  List<SaleRecord> get sales {
    return List.unmodifiable(_sales.sales);
  }

  int dayTotalInCents(DateTime day) {
    return _sales.dayTotalInCents(day);
  }

  DateTime? bestDay() {
    return _sales.bestDay();
  }

  int bestDayTotalInCents() {
    DateTime? day = _sales.bestDay();
    if (day == null) {
      return 0;
    }
    return _sales.dayTotalInCents(day);
  }

  Product addProduct({
    required String name,
    required int capacity,
    required double price,
  }) {
    return _inventory.addProduct(
      name: name,
      price: price,
      shelfCapacity: capacity,
    );
  }

  Product changePrice({required String productId, required double newPrice}) {
    return _inventory.changePrice(
      productId: productId,
      newPrice: newPrice,
    );
  }

  Product deleteProduct({required String productId}) {
    return _inventory.deleteProduct(productId: productId);
  }

  Restock restock({
    required String productId,
    required int quantity,
    required DateTime day,
  }) {
    return _inventory.restock(
      productId: productId,
      quantity: quantity,
      day: day,
    );
  }

  SaleRecord sell({
    required String productId,
    required int quantity,
    required DateTime day,
  }) {
    return _sales.sell(
      productId: productId,
      quantity: quantity,
      day: day,
    );
  }
}
