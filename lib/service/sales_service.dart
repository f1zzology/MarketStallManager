import '../model/product.dart';
import '../model/sale_record.dart';
import 'inventory_service.dart';

class SalesService {
  final InventoryService inventory;
  final List<SaleRecord> _sales = [];

  SalesService(this.inventory);

  List<SaleRecord> get sales => List.unmodifiable(_sales);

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
    int priceAtSale = product.priceInCents;
    String nameAtSale = product.name;

    inventory.takeFromStock(productId: productId, quantity: quantity);
    SaleRecord sale =
        SaleRecord(day, productId, nameAtSale, quantity, priceAtSale);
    _sales.add(sale);
    return sale;
  }

  int dayTotalInCents(DateTime day) {
    int total = 0;
    for (SaleRecord sale in _sales) {
      if (isSameDay(sale.day, day)) {
        total += sale.totalInCents;
      }
    }
    return total;
  }

  int get totalRevenueInCents {
    int total = 0;
    for (SaleRecord sale in _sales) {
      total += sale.totalInCents;
    }
    return total;
  }

  double get totalRevenueInDollars => totalRevenueInCents / 100;

  Map<DateTime, int> revenueByDay() {
    Map<DateTime, int> totals = {};
    for (SaleRecord sale in _sales) {
      DateTime day = DateTime(sale.day.year, sale.day.month, sale.day.day);
      totals[day] = (totals[day] ?? 0) + sale.totalInCents;
    }
    return totals;
  }

  DateTime? bestDay() {
    DateTime? best;
    int bestTotal = -1;
    for (MapEntry<DateTime, int> entry in revenueByDay().entries) {
      if (entry.value > bestTotal) {
        best = entry.key;
        bestTotal = entry.value;
      }
    }
    return best;
  }

  int bestDayTotal() => bestDay() == null ? 0 : dayTotalInCents(bestDay()!);

  DateTime? bestSalesDay() => bestDay();

  int bestSalesDayTotalCents() => bestDayTotal();

  String formatDayTotal(DateTime day) => formatCents(dayTotalInCents(day));

  bool isSameDay(DateTime a, DateTime b) {
    if (a.year == b.year && a.month == b.month && a.day == b.day) {
      return true;
    }
    return false;
  }
}
