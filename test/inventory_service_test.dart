import 'package:market_stall_manager/model/product.dart';
import 'package:market_stall_manager/model/restock.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:test/test.dart';

void main() {
  final day = DateTime(2026, 11, 9, 8, 30);

  InventoryService serviceWithCoke() {
    InventoryService inventory = InventoryService();
    inventory.addProduct(
      id: 'P1',
      name: 'Coca-Cola Can',
      price: 0.75,
      lowStockThreshold: 5,
    );
    return inventory;
  }

  group('addProduct', () {
    test('adds a product with an empty stock record', () {
      InventoryService inventory = InventoryService();

      Product product = inventory.addProduct(
        id: 'P1',
        name: 'Coca-Cola Can',
        price: 0.75,
        lowStockThreshold: 5,
      );

      expect(inventory.products.length, 1);
      expect(product.name, 'Coca-Cola Can');
      expect(product.price, 0.75);
      expect(product.stock.quantity, 0);
      expect(product.stock.lowStockThreshold, 5);
      expect(product.restocks.length, 0);
    });

    test('rejects a duplicate name', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.addProduct(
          id: 'P2',
          name: 'Coca-Cola Can',
          price: 0.75,
          lowStockThreshold: 5,
        ),
        throwsException,
      );
      expect(inventory.products.length, 1);
    });

    test('rejects a duplicate name with different case', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.addProduct(
          id: 'P2',
          name: 'coca-cola can',
          price: 0.75,
          lowStockThreshold: 5,
        ),
        throwsException,
      );
      expect(inventory.products.length, 1);
    });

    test('rejects a duplicate id', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.addProduct(
          id: 'P1',
          name: 'Pepsi Can',
          price: 0.75,
          lowStockThreshold: 5,
        ),
        throwsException,
      );
      expect(inventory.products.length, 1);
    });

    test('rejects a zero price', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          id: 'P1',
          name: 'Coca-Cola Can',
          price: 0,
          lowStockThreshold: 5,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a negative price', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          id: 'P1',
          name: 'Coca-Cola Can',
          price: -1,
          lowStockThreshold: 5,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects an empty name', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          id: 'P1',
          name: '   ',
          price: 0.75,
          lowStockThreshold: 5,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a negative low-stock threshold', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          id: 'P1',
          name: 'Coca-Cola Can',
          price: 0.75,
          lowStockThreshold: -1,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });
  });

  group('changePrice', () {
    test('updates the price of an existing product', () {
      InventoryService inventory = serviceWithCoke();

      Product updated = inventory.changePrice(productId: 'P1', newPrice: 1.00);

      expect(updated.id, 'P1');
      expect(updated.price, 1.00);
      expect(inventory.findById('P1')!.price, 1.00);
    });

    test('rejects an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.changePrice(productId: 'P99', newPrice: 1.00),
        throwsException,
      );
    });

    test('rejects a zero price and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.changePrice(productId: 'P1', newPrice: 0),
        throwsException,
      );
      expect(inventory.findById('P1')!.price, 0.75);
    });

    test('rejects a negative price and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.changePrice(productId: 'P1', newPrice: -2),
        throwsException,
      );
      expect(inventory.findById('P1')!.price, 0.75);
    });
  });

  group('restock', () {
    test('increases stock and records the delivery', () {
      InventoryService inventory = serviceWithCoke();

      Restock restock = inventory.restock(
        productId: 'P1',
        quantity: 24,
        day: day,
      );

      Product product = inventory.findById('P1')!;
      expect(product.stock.quantity, 24);
      expect(product.restocks.length, 1);
      expect(restock.quantity, 24);
      expect(restock.day, day);
    });

    test('rejects a zero quantity and changes nothing', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.restock(productId: 'P1', quantity: 0, day: day),
        throwsException,
      );

      Product product = inventory.findById('P1')!;
      expect(product.stock.quantity, 0);
      expect(product.restocks.length, 0);
    });

    test('rejects a negative quantity and changes nothing', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.restock(productId: 'P1', quantity: -3, day: day),
        throwsException,
      );

      Product product = inventory.findById('P1')!;
      expect(product.stock.quantity, 0);
      expect(product.restocks.length, 0);
    });

    test('rejects a restock for an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.restock(productId: 'P99', quantity: 5, day: day),
        throwsException,
      );
    });
  });

  group('deleteProduct', () {
    test('removes the product from the inventory', () {
      InventoryService inventory = serviceWithCoke();

      Product removed = inventory.deleteProduct(productId: 'P1');

      expect(removed.id, 'P1');
      expect(inventory.products.length, 0);
      expect(inventory.findById('P1'), null);
    });

    test('rejects an unknown product and keeps the list unchanged', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.deleteProduct(productId: 'P99'),
        throwsException,
      );
      expect(inventory.products.length, 1);
      expect(inventory.findById('P1'), isNotNull);
    });

    test('frees the id and name for a new product', () {
      InventoryService inventory = serviceWithCoke();
      inventory.deleteProduct(productId: 'P1');

      inventory.addProduct(
        id: 'P1',
        name: 'Coca-Cola Can',
        price: 0.75,
        lowStockThreshold: 5,
      );

      expect(inventory.products.length, 1);
    });
  });

  group('lowStockProducts', () {
    test('includes products at or below the threshold', () {
      InventoryService inventory = InventoryService();
      inventory.addProduct(
          id: 'EMPTY', name: 'Empty', price: 1.00, lowStockThreshold: 5);
      inventory.addProduct(
          id: 'AT', name: 'At threshold', price: 1.00, lowStockThreshold: 5);
      inventory.addProduct(
          id: 'ABOVE',
          name: 'Above threshold',
          price: 1.00,
          lowStockThreshold: 5);
      inventory.restock(productId: 'AT', quantity: 5, day: day);
      inventory.restock(productId: 'ABOVE', quantity: 6, day: day);

      List<String> lowIds = [];
      for (Product product in inventory.lowStockProducts()) {
        lowIds.add(product.id);
      }

      expect(lowIds.contains('EMPTY'), true);
      expect(lowIds.contains('AT'), true);
      expect(lowIds.contains('ABOVE'), false);
    });

    test('a threshold of zero only warns when stock is empty', () {
      InventoryService inventory = InventoryService();
      inventory.addProduct(
          id: 'P1', name: 'Water Bottle', price: 0.50, lowStockThreshold: 0);

      expect(inventory.lowStockProducts().length, 1);

      inventory.restock(productId: 'P1', quantity: 1, day: day);

      expect(inventory.lowStockProducts().length, 0);
    });
  });
}
