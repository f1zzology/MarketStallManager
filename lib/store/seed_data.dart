import '../model/product.dart';
import '../service/inventory_service.dart';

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
    price: 2.00,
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
