import 'package:material_ui/material_ui.dart';

import 'model/product.dart';
import 'service/inventory_service.dart';

void main() {
  runApp(MarketStallApp(inventory: seedInventory()));
}

// Sample data so the first screen has something to show. Delete once the
// ProductListScreen reads real input.
InventoryService seedInventory() {
  InventoryService inventory = InventoryService();
  DateTime day = DateTime.now();

  Product coke = inventory.addProduct(
    name: 'Coca-Cola Can',
    price: 1.50,
    shelfCapacity: 40,
  );
  Product chips = inventory.addProduct(
    name: 'Lays Chips',
    price: 2.00,
    shelfCapacity: 24,
  );
  inventory.addProduct(
    name: 'Water Bottle',
    price: 1.00,
    shelfCapacity: 30,
  );

  inventory.restock(productId: coke.id, quantity: 8, day: day);
  inventory.restock(productId: chips.id, quantity: 2, day: day);
  return inventory;
}

class MarketStallApp extends StatelessWidget {
  const MarketStallApp({super.key, required this.inventory});

  final InventoryService inventory;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Market Stall Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: ProductListScreen(inventory: inventory),
    );
  }
}

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key, required this.inventory});

  final InventoryService inventory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Market Stall Manager')),
      body: ListView.separated(
        itemCount: inventory.products.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          Product product = inventory.products[index];
          return ListTile(
            title: Text(product.name),
            subtitle: Text(
              '${product.stock.quantity}/${product.stock.capacity} in stock',
            ),
            trailing: Text('\$${formatCents(product.priceInCents)}'),
          );
        },
      ),
    );
  }
}
