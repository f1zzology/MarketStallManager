import 'package:market_stall_manager/model/product.dart';
import 'package:market_stall_manager/model/restock.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:test/test.dart';

void main() {
  final day = DateTime(2026, 11, 9, 8, 30);

  InventoryService serviceWithCoke() {
    InventoryService inventory = InventoryService();
    inventory.addProduct(
      name: 'Coca-Cola Can',
      price: 0.75,
      shelfCapacity: 40,
    );
    return inventory;
  }

  group('addProduct', () {
    test('adds a product with an empty stock record', () {
      InventoryService inventory = InventoryService();

      Product product = inventory.addProduct(
        name: 'Coca-Cola Can',
        price: 0.75,
        shelfCapacity: 40,
      );

      expect(inventory.products.length, 1);
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(product.id),
        isTrue,
      );
      expect(product.name, 'Coca-Cola Can');
      expect(product.priceInCents, 75);
      expect(product.stock.quantity, 0);
      expect(product.stock.capacity, 40);
      expect(product.stock.lowStockPercentage, 30);
      expect(product.stock.lowStockThreshold, 12);
      expect(product.restocks.length, 0);
    });

    test('reads a whole-dollar price as dollars, not cents', () {
      InventoryService inventory = InventoryService();

      Product product = inventory.addProduct(
        name: 'Water Bottle',
        price: 2,
        shelfCapacity: 10,
      );

      expect(product.priceInCents, 200);
    });

    test('calculates the threshold from capacity percentage', () {
      InventoryService inventory = InventoryService();

      Product product = inventory.addProduct(
        name: 'Water Bottle',
        price: 0.50,
        shelfCapacity: 66,
      );

      expect(product.stock.lowStockThreshold, 20);

      Product customPercentage = inventory.addProduct(
        name: 'Soda',
        price: 1.00,
        shelfCapacity: 50,
        lowStockPercentage: 10,
      );
      expect(customPercentage.stock.lowStockThreshold, 5);
    });

    test('rejects a duplicate name', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.addProduct(
          name: 'Coca-Cola Can',
          price: 0.75,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 1);
    });

    test('rejects a duplicate name with different case', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.addProduct(
          name: 'coca-cola can',
          price: 0.75,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 1);
    });

    test('rejects a duplicate name with extra spaces inside', () {
      InventoryService inventory = InventoryService();
      inventory.addProduct(
        name: 'Coca Cola',
        price: 0.75,
        shelfCapacity: 40,
      );

      expect(
        () => inventory.addProduct(
          name: 'Coca  Cola',
          price: 0.75,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 1);
      expect(inventory.products.single.name, 'Coca Cola');
    });

    test('creates a different UUID for each product', () {
      InventoryService inventory = serviceWithCoke();
      String firstId = inventory.products.single.id;

      Product product = inventory.addProduct(
        name: 'Pepsi Can',
        price: 0.75,
        shelfCapacity: 40,
      );

      expect(product.id, isNot(firstId));
      expect(
        inventory.products.map((product) => product.id).toSet().length,
        2,
      );
    });

    test('rejects a zero price', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          name: 'Coca-Cola Can',
          price: 0,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a negative price', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          name: 'Coca-Cola Can',
          price: -1,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a price that rounds down to zero cents', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          name: 'Coca-Cola Can',
          price: 0.001,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a price that is not a finite number', () {
      InventoryService inventory = InventoryService();

      for (double price in [double.nan, double.infinity]) {
        expect(
          () => inventory.addProduct(
            name: 'Coca-Cola Can',
            price: price,
            shelfCapacity: 40,
          ),
          throwsException,
        );
      }
      expect(inventory.products.length, 0);
    });

    test('rejects an empty name', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          name: '   ',
          price: 0.75,
          shelfCapacity: 40,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a non-positive shelf capacity', () {
      InventoryService inventory = InventoryService();

      expect(
        () => inventory.addProduct(
          name: 'Coca-Cola Can',
          price: 0.75,
          shelfCapacity: 0,
        ),
        throwsException,
      );
      expect(inventory.products.length, 0);
    });

    test('rejects a low-stock percentage outside 0 to 100', () {
      for (int percentage in [-1, 101]) {
        InventoryService inventory = InventoryService();

        expect(
          () => inventory.addProduct(
            name: 'Coca-Cola Can',
            price: 0.75,
            shelfCapacity: 40,
            lowStockPercentage: percentage,
          ),
          throwsException,
        );
        expect(inventory.products, isEmpty);
      }
    });
  });

  group('changePrice', () {
    test('updates the price of an existing product', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Product updated =
          inventory.changePrice(productId: productId, newPrice: 1.00);

      expect(updated.id, productId);
      expect(updated.priceInCents, 100);
      expect(inventory.findById(productId)!.priceInCents, 100);
    });

    test('reads a whole-dollar price as dollars, not cents', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Product updated =
          inventory.changePrice(productId: productId, newPrice: 3);

      expect(updated.priceInCents, 300);
    });

    test('rejects an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.changePrice(productId: 'unknown', newPrice: 1.00),
        throwsException,
      );
    });

    test('rejects a zero price and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      expect(
        () => inventory.changePrice(productId: productId, newPrice: 0),
        throwsException,
      );
      expect(inventory.findById(productId)!.priceInCents, 75);
    });

    test('rejects a negative price and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      expect(
        () => inventory.changePrice(productId: productId, newPrice: -2),
        throwsException,
      );
      expect(inventory.findById(productId)!.priceInCents, 75);
    });

    test('rejects a price that rounds down to zero cents', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      expect(
        () => inventory.changePrice(productId: productId, newPrice: 0.004),
        throwsException,
      );
      expect(inventory.findById(productId)!.priceInCents, 75);
    });

    test('rejects a non-finite price and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      for (double price in [double.nan, double.infinity]) {
        expect(
          () => inventory.changePrice(productId: productId, newPrice: price),
          throwsException,
        );
        expect(inventory.findById(productId)!.priceInCents, 75);
      }
    });
  });

  group('changeName', () {
    test('renames a product and keeps its other details', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;
      inventory.restock(productId: productId, quantity: 5, day: day);

      Product updated =
          inventory.changeName(productId: productId, newName: 'Coke Zero');

      expect(updated.id, productId);
      expect(updated.name, 'Coke Zero');
      expect(updated.priceInCents, 75);
      expect(updated.stock.quantity, 5);
      expect(updated.restocks.length, 1);
      expect(inventory.findById(productId)!.name, 'Coke Zero');
    });

    test('trims extra spaces from the new name', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Product updated = inventory.changeName(
        productId: productId,
        newName: '  Coke   Zero  ',
      );

      expect(updated.name, 'Coke Zero');
    });

    test('allows changing the case of the same product name', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Product updated = inventory.changeName(
        productId: productId,
        newName: 'coca-cola can',
      );

      expect(updated.name, 'coca-cola can');
      expect(inventory.products.length, 1);
    });

    test('rejects an empty name and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      expect(
        () => inventory.changeName(productId: productId, newName: '   '),
        throwsException,
      );
      expect(inventory.findById(productId)!.name, 'Coca-Cola Can');
    });

    test('rejects a name already used by another product', () {
      InventoryService inventory = serviceWithCoke();
      Product chips = inventory.addProduct(
        name: 'Lays Chips',
        price: 2.00,
        shelfCapacity: 20,
      );
      String cokeId = inventory.products[0].id;

      expect(
        () => inventory.changeName(
          productId: cokeId,
          newName: '  lays   chips ',
        ),
        throwsException,
      );
      expect(inventory.findById(cokeId)!.name, 'Coca-Cola Can');
      expect(inventory.findById(chips.id)!.name, 'Lays Chips');
    });

    test('rejects an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.changeName(productId: 'unknown', newName: 'Pepsi'),
        throwsException,
      );
    });
  });

  group('findByName', () {
    test('finds a product by name', () {
      InventoryService inventory = serviceWithCoke();

      expect(inventory.findByName('Coca-Cola Can')?.name, 'Coca-Cola Can');
    });

    test('finds the right product ignoring case and extra spaces', () {
      InventoryService inventory = serviceWithCoke();
      Product chips = inventory.addProduct(
        name: 'Lays Chips',
        price: 2.00,
        shelfCapacity: 20,
      );

      expect(inventory.findByName('  lays   chips  ')?.id, chips.id);
    });

    test('returns null for an unknown name', () {
      InventoryService inventory = serviceWithCoke();

      expect(inventory.findByName('Pepsi Can'), isNull);
    });
  });

  group('changeLowStockPercentage', () {
    test('updates the warning line and keeps the stock', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;
      inventory.restock(productId: productId, quantity: 15, day: day);

      Product updated = inventory.changeLowStockPercentage(
        productId: productId,
        lowStockPercentage: 50,
      );

      expect(updated.id, productId);
      expect(updated.stock.quantity, 15);
      expect(updated.stock.lowStockPercentage, 50);
      expect(updated.stock.lowStockThreshold, 20);
      expect(updated.stock.isLowStock, isTrue);
      expect(inventory.findById(productId)!.stock.lowStockThreshold, 20);
    });

    test('accepts the edge values zero and one hundred', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Product zero = inventory.changeLowStockPercentage(
        productId: productId,
        lowStockPercentage: 0,
      );
      expect(zero.stock.lowStockPercentage, 0);
      expect(zero.stock.lowStockThreshold, 0);

      Product hundred = inventory.changeLowStockPercentage(
        productId: productId,
        lowStockPercentage: 100,
      );
      expect(hundred.stock.lowStockPercentage, 100);
      expect(hundred.stock.lowStockThreshold, 39);
    });

    test('rejects percentages outside 0 to 100 and keeps the old one', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      for (int percentage in [-1, 101]) {
        expect(
          () => inventory.changeLowStockPercentage(
            productId: productId,
            lowStockPercentage: percentage,
          ),
          throwsException,
        );
      }
      expect(inventory.findById(productId)!.stock.lowStockPercentage, 30);
      expect(inventory.findById(productId)!.stock.lowStockThreshold, 12);
    });

    test('rejects an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.changeLowStockPercentage(
          productId: 'unknown',
          lowStockPercentage: 50,
        ),
        throwsException,
      );
    });
  });

  group('restock', () {
    test('increases stock and records the delivery', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Restock restock = inventory.restock(
        productId: productId,
        quantity: 24,
        day: day,
      );

      Product product = inventory.findById(productId)!;
      expect(product.stock.quantity, 24);
      expect(product.stock.capacity, 40);
      expect(product.stock.lowStockThreshold, 12);
      expect(product.restocks.length, 1);
      expect(restock.quantity, 24);
      expect(restock.day, day);
    });

    test('does not allow stock to exceed shelf capacity', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      inventory.restock(productId: productId, quantity: 40, day: day);

      expect(
        () => inventory.restock(productId: productId, quantity: 1, day: day),
        throwsException,
      );

      Product product = inventory.findById(productId)!;
      expect(product.stock.quantity, 40);
      expect(product.restocks.length, 1);
    });

    test('rejects a zero quantity and changes nothing', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      expect(
        () => inventory.restock(productId: productId, quantity: 0, day: day),
        throwsException,
      );

      Product product = inventory.findById(productId)!;
      expect(product.stock.quantity, 0);
      expect(product.restocks.length, 0);
    });

    test('rejects a negative quantity and changes nothing', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      expect(
        () => inventory.restock(productId: productId, quantity: -3, day: day),
        throwsException,
      );

      Product product = inventory.findById(productId)!;
      expect(product.stock.quantity, 0);
      expect(product.restocks.length, 0);
    });

    test('rejects a restock for an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.restock(productId: 'unknown', quantity: 5, day: day),
        throwsException,
      );
    });
  });

  group('takeFromStock', () {
    test('reduces stock and keeps the restock history', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;
      inventory.restock(productId: productId, quantity: 10, day: day);

      Product updated =
          inventory.takeFromStock(productId: productId, quantity: 3);

      expect(updated.id, productId);
      expect(updated.stock.quantity, 7);
      expect(updated.restocks.length, 1);
      expect(inventory.findById(productId)!.stock.quantity, 7);
    });

    test('can take exactly the remaining stock', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;
      inventory.restock(productId: productId, quantity: 4, day: day);

      Product updated =
          inventory.takeFromStock(productId: productId, quantity: 4);

      expect(updated.stock.quantity, 0);
    });

    test('rejects taking more than the stock on hand', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;
      inventory.restock(productId: productId, quantity: 4, day: day);

      expect(
        () => inventory.takeFromStock(productId: productId, quantity: 5),
        throwsException,
      );
      expect(inventory.findById(productId)!.stock.quantity, 4);
    });

    test('rejects zero and negative quantities', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;
      inventory.restock(productId: productId, quantity: 4, day: day);

      for (int quantity in [0, -2]) {
        expect(
          () => inventory.takeFromStock(
            productId: productId,
            quantity: quantity,
          ),
          throwsException,
        );
      }
      expect(inventory.findById(productId)!.stock.quantity, 4);
    });

    test('rejects an unknown product', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.takeFromStock(productId: 'unknown', quantity: 1),
        throwsException,
      );
    });
  });

  group('deleteProduct', () {
    test('removes the product from the inventory', () {
      InventoryService inventory = serviceWithCoke();
      String productId = inventory.products.single.id;

      Product removed = inventory.deleteProduct(productId: productId);

      expect(removed.id, isNotEmpty);
      expect(inventory.products.length, 0);
      expect(inventory.findById(removed.id), null);
    });

    test('rejects an unknown product and keeps the list unchanged', () {
      InventoryService inventory = serviceWithCoke();

      expect(
        () => inventory.deleteProduct(productId: 'unknown'),
        throwsException,
      );
      expect(inventory.products.length, 1);
      expect(inventory.findById(inventory.products.single.id), isNotNull);
    });

    test('allows reusing a name without reusing the deleted id', () {
      InventoryService inventory = serviceWithCoke();
      String deletedId = inventory.products.single.id;
      inventory.deleteProduct(productId: deletedId);

      Product product = inventory.addProduct(
        name: 'Coca-Cola Can',
        price: 0.75,
        shelfCapacity: 40,
      );

      expect(inventory.products.length, 1);
      expect(product.id, isNot(deletedId));
    });
  });

  group('lowStockProducts', () {
    test('includes products at or below the threshold', () {
      InventoryService inventory = InventoryService();
      Product empty = inventory.addProduct(
        name: 'Empty',
        price: 1.00,
        shelfCapacity: 16,
      );
      Product atThreshold = inventory.addProduct(
        name: 'At threshold',
        price: 1.00,
        shelfCapacity: 16,
      );
      Product aboveThreshold = inventory.addProduct(
        name: 'Above threshold',
        price: 1.00,
        shelfCapacity: 16,
      );
      inventory.restock(productId: atThreshold.id, quantity: 5, day: day);
      inventory.restock(productId: aboveThreshold.id, quantity: 6, day: day);

      List<String> lowIds =
          inventory.lowStockProducts().map((product) => product.id).toList();

      expect(lowIds, contains(empty.id));
      expect(lowIds, contains(atThreshold.id));
      expect(lowIds, isNot(contains(aboveThreshold.id)));
    });

    test('a threshold of zero only warns when stock is empty', () {
      InventoryService inventory = InventoryService();
      Product water = inventory.addProduct(
        name: 'Water Bottle',
        price: 0.50,
        shelfCapacity: 10,
        lowStockPercentage: 0,
      );

      expect(inventory.lowStockProducts().length, 1);

      inventory.restock(productId: water.id, quantity: 1, day: day);

      expect(inventory.lowStockProducts().length, 0);
    });

    test('a full one-item shelf is not low and can be restocked', () {
      InventoryService inventory = InventoryService();
      Product bulky = inventory.addProduct(
        name: 'Sack of Rice',
        price: 12.00,
        shelfCapacity: 1,
      );
      Product emptyBulky = inventory.addProduct(
        name: 'Sack of Flour',
        price: 10.00,
        shelfCapacity: 1,
      );

      inventory.restock(productId: bulky.id, quantity: 1, day: day);

      List<String> lowIds =
          inventory.lowStockProducts().map((product) => product.id).toList();
      expect(lowIds, contains(emptyBulky.id));
      expect(lowIds, isNot(contains(bulky.id)));
    });

    test('a full shelf is never low even at 100 percent', () {
      InventoryService inventory = InventoryService();
      Product product = inventory.addProduct(
        name: 'Water Bottle',
        price: 0.50,
        shelfCapacity: 40,
        lowStockPercentage: 100,
      );

      expect(product.stock.lowStockThreshold, 39);

      inventory.restock(productId: product.id, quantity: 40, day: day);
      expect(inventory.lowStockProducts(), isEmpty);

      inventory.takeFromStock(productId: product.id, quantity: 1);
      expect(inventory.lowStockProducts().length, 1);
    });

    test('a one-item shelf at 100 percent warns only when empty', () {
      InventoryService inventory = InventoryService();
      Product product = inventory.addProduct(
        name: 'Sack of Rice',
        price: 12.00,
        shelfCapacity: 1,
        lowStockPercentage: 100,
      );

      expect(product.stock.lowStockThreshold, 0);

      inventory.restock(productId: product.id, quantity: 1, day: day);
      expect(inventory.lowStockProducts(), isEmpty);
    });
  });
}
