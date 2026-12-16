// ignore_for_file: avoid_print -- CLI demo, print is the output.
import 'package:market_stall_manager/model/product.dart';
import 'package:market_stall_manager/model/sale_record.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';

void main() {
  final InventoryService inventory = InventoryService();
  final SalesService sales = SalesService(inventory);
  final DateTime today = DateTime(2026, 11, 16, 9, 0);
  final DateTime tomorrow = DateTime(2026, 11, 17, 10, 30);

  print('=== 1. Adding Products ===');
  final Product coke = inventory.addProduct(
    name: 'Coca-Cola Can',
    price: 1.50,
    shelfCapacity: 40,
  );
  final Product chips = inventory.addProduct(
    name: 'Lays Chips',
    price: 2.00,
    shelfCapacity: 20,
  );
  final Product water = inventory.addProduct(
    name: 'Water Bottle',
    price: 1.00,
    shelfCapacity: 10,
  );
  for (final Product p in inventory.products) {
    print('Added: ${p.id} - ${p.name} (\$${formatCents(p.priceInCents)})');
  }

  print('\n=== 2. Restocking ===');
  inventory.restock(productId: coke.id, quantity: 10, day: today);
  inventory.restock(productId: chips.id, quantity: 5, day: today);
  inventory.restock(productId: water.id, quantity: 4, day: today);
  for (final Product p in inventory.products) {
    print('${p.name}: ${p.stock.quantity} in stock '
        '(${p.restocks.length} restock(s))');
  }

  print('\n=== 3. Making Sales ===');
  final SaleRecord s1 = sales.sell(productId: coke.id, quantity: 6, day: today);
  print(
      'Sold ${s1.quantity}x ${coke.id} @ \$${formatCents(s1.unitPriceInCents)} '
      '= \$${formatCents(s1.totalInCents)}');

  final SaleRecord s2 =
      sales.sell(productId: chips.id, quantity: 2, day: today);
  print(
      'Sold ${s2.quantity}x ${chips.id} @ \$${formatCents(s2.unitPriceInCents)} '
      '= \$${formatCents(s2.totalInCents)}');

  print('\n=== 4. Changing Price & Selling Again ===');
  inventory.changePrice(productId: coke.id, newPrice: 2.00);
  final SaleRecord s3 =
      sales.sell(productId: coke.id, quantity: 1, day: tomorrow);
  print(
      'Sold ${s3.quantity}x ${coke.id} @ \$${formatCents(s3.unitPriceInCents)} '
      '= \$${formatCents(s3.totalInCents)}');

  print('\n=== 5. Day Totals ===');
  print('Today total: \$${formatCents(sales.dayTotalInCents(today))}');
  print('Tomorrow total: \$${formatCents(sales.dayTotalInCents(tomorrow))}');

  print('\n=== 6. Low Stock Products ===');
  for (final Product p in inventory.lowStockProducts()) {
    print('LOW STOCK: ${p.name} '
        '(${p.stock.quantity}/${p.stock.capacity}; '
        'threshold ${p.stock.lowStockThreshold} '
        'at ${p.stock.lowStockPercentage}%)');
  }

  print('\n=== 7. Deleting a Product ===');
  inventory.deleteProduct(productId: water.id);
  print('Deleted ${water.id}. Remaining: '
      '${inventory.products.map((p) => p.id).join(', ')}');

  print('\n=== 8. Error Handling Checks ===');
  try {
    sales.sell(productId: coke.id, quantity: 99, day: today);
  } catch (e) {
    print('Caught expected error: $e');
  }
  try {
    inventory.addProduct(
      name: 'coca-cola can',
      price: 1.50,
      shelfCapacity: 40,
    );
  } catch (e) {
    print('Caught expected error: $e');
  }
}
