import '../model/product.dart';
import '../model/sale_record.dart';
import 'inventory_service.dart';

class SalesService {
  final InventoryService inventory;
  final List<SaleRecord> _sales = [];

  SalesService(this.inventory);

  List<SaleRecord> get sales => _sales;

  SaleRecord sell({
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
    String nameAtSale = product.name;

    inventory.takeFromStock(productId: productId, quantity: quantity);
    SaleRecord sale =
        SaleRecord(day, productId, nameAtSale, quantity, priceAtSale);
    _sales.add(sale);
    return sale;
  }

  double dayTotal(DateTime day) {
    double total = 0;
    for (SaleRecord sale in _sales) {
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
