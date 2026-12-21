import '../model/product.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';

InventoryService seedInventory() {
  InventoryService inventory = InventoryService();
  DateTime day = DateTime.now();

  Product coke = inventory.addProduct(
    name: 'Coca-Cola Can',
    shelfCapacity: 40,
    price: 1.50,
  );
  Product chips = inventory.addProduct(
    name: 'Lays Chips',
    shelfCapacity: 24,
    price: 2.50,
  );
  inventory.addProduct(
    name: 'Water Bottle',
    shelfCapacity: 30,
    price: 1.00,
  );

  inventory.restock(productId: coke.id, quantity: 8, day: day);
  inventory.restock(productId: chips.id, quantity: 2, day: day);
  return inventory;
}

void seedSales(SalesService sales) {
  final now = DateTime.now();
  final coke = sales.inventory.products.firstWhere(
    (product) => product.name == 'Coca-Cola Can',
  );
  final chips = sales.inventory.products.firstWhere(
    (product) => product.name == 'Lays Chips',
  );
  final today = DateTime(now.year, now.month, now.day);

  sales.sell(
    productId: coke.id,
    quantity: 2,
    day: DateTime(today.year, today.month, today.day, 9, 15),
  );
  sales.sell(
    productId: chips.id,
    quantity: 1,
    day: DateTime(today.year, today.month, today.day, 11, 40),
  );
}
