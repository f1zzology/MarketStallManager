import '../model/product.dart';
import '../model/saleRecord.dart';
import 'inventory_service.dart';

class SalesService {
  final InventoryService inventory;
  final List<Salerecord> _sales = [];

  SalesService(this.inventory);

  List<Salerecord> get sales => _sales;

  Salerecord sell({
    required String productId,
    required int quantity,
    required DateTime day,
  }) {
    if (quantity <= 0) {
      throw Exception('Sale quantity must be greater than zero');
    }
    Product? product = inventory.findById(productId);
    if (product == null) {
      throw Exception('Product with id "$productId" not found');
    }
    double priceAtSale = product.price;

    inventory.takeFromStock(productId: productId, quantity: quantity);
    Salerecord sale = Salerecord(day, productId, quantity, priceAtSale);
    _sales.add(sale);
    return sale;
  }

  double dayTotal(DateTime day) {
    double total = 0;
    for (Salerecord sale in _sales) {
      if (isSameDay(sale.day, day)) {
        total += sale.total;
      }
    }
    return total;
  }

  bool isSameDay(DateTime a, DateTime b) {
    if (a.year == b.year && a.month == b.month && a.day == b.day) {
      return true;
    }
    return false;
  }
}
