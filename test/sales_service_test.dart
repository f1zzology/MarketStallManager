import 'package:market_stall_manager/model/sale_record.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';
import 'package:test/test.dart';

void main() {
  final day = DateTime(2026, 11, 9, 9);
  final nextDay = DateTime(2026, 11, 10, 9);

  String idAt(SalesService sales, int index) =>
      sales.inventory.products[index].id;

  SalesService stall({int stock = 10}) {
    InventoryService inventory = InventoryService();
    inventory.addProduct(
      name: 'Coca-Cola Can',
      price: 1.50,
      shelfCapacity: 40,
    );
    inventory.addProduct(
      name: 'Lays Chips',
      price: 2.00,
      shelfCapacity: 40,
    );
    inventory.restock(
        productId: inventory.products[0].id, quantity: stock, day: day);
    inventory.restock(
        productId: inventory.products[1].id, quantity: stock, day: day);
    return SalesService(inventory);
  }

  group('sell', () {
    test('reduces stock and records the price at sale time', () {
      SalesService sales = stall();

      SaleRecord sale =
          sales.sell(productId: idAt(sales, 0), quantity: 3, day: day);

      expect(sale.quantity, 3);
      expect(sale.unitPrice, 1.50);
      expect(sale.total, 4.50);
      expect(sale.productName, 'Coca-Cola Can');
      expect(sales.sales.length, 1);
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 7);
      expect(sales.dayTotal(day), 4.50);
    });

    test('keeps the product name after the product is deleted', () {
      SalesService sales = stall();
      String id = idAt(sales, 0);

      SaleRecord sale = sales.sell(productId: id, quantity: 3, day: day);
      sales.inventory.deleteProduct(productId: id);

      expect(sales.inventory.findById(id), isNull);
      expect(sale.productName, 'Coca-Cola Can');
      expect(sales.sales.single.productName, 'Coca-Cola Can');
      expect(sales.dayTotal(day), 4.50);
    });

    test('can sell exactly the remaining stock', () {
      SalesService sales = stall(stock: 2);

      SaleRecord sale =
          sales.sell(productId: idAt(sales, 0), quantity: 2, day: day);

      expect(sale.quantity, 2);
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 0);
    });

    test('rejects selling more than the stock on hand', () {
      SalesService sales = stall(stock: 2);

      expect(
        () => sales.sell(productId: idAt(sales, 0), quantity: 3, day: day),
        throwsException,
      );
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 2);
      expect(sales.sales.length, 0);
      expect(sales.dayTotal(day), 0);
    });

    test('rejects a product with no stock left', () {
      SalesService sales = stall(stock: 1);
      sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);

      expect(
        () => sales.sell(productId: idAt(sales, 0), quantity: 1, day: day),
        throwsException,
      );
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 0);
    });

    test('rejects a zero quantity', () {
      SalesService sales = stall();

      expect(
        () => sales.sell(productId: idAt(sales, 0), quantity: 0, day: day),
        throwsException,
      );
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 10);
      expect(sales.sales.length, 0);
    });

    test('rejects a negative quantity', () {
      SalesService sales = stall();

      expect(
        () => sales.sell(productId: idAt(sales, 0), quantity: -1, day: day),
        throwsException,
      );
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 10);
      expect(sales.sales.length, 0);
    });

    test('rejects an unknown product', () {
      SalesService sales = stall();

      expect(
        () => sales.sell(productId: 'P99', quantity: 1, day: day),
        throwsException,
      );
      expect(sales.sales.length, 0);
    });

    test('a failed sale does not change the day total', () {
      SalesService sales = stall(stock: 5);
      sales.sell(productId: idAt(sales, 0), quantity: 2, day: day);
      double before = sales.dayTotal(day);

      expect(
        () => sales.sell(productId: idAt(sales, 0), quantity: 99, day: day),
        throwsException,
      );

      expect(sales.dayTotal(day), before);
      expect(sales.sales.length, 1);
    });
  });

  group('dayTotal', () {
    test('only counts sales from that day', () {
      SalesService sales = stall();
      sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 2, day: nextDay);

      expect(sales.dayTotal(day), 1.50);
      expect(sales.dayTotal(nextDay), 4.00);
    });

    test('sums sales of different products on the same day', () {
      SalesService sales = stall();
      sales.sell(productId: idAt(sales, 0), quantity: 2, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 1, day: day);

      expect(sales.dayTotal(day), 5.00);
    });

    test('counts sales at any time of the same day together', () {
      SalesService sales = stall();
      sales.sell(
          productId: idAt(sales, 0),
          quantity: 1,
          day: DateTime(2026, 11, 9, 7));
      sales.sell(
        productId: idAt(sales, 0),
        quantity: 1,
        day: DateTime(2026, 11, 9, 18, 45),
      );

      expect(sales.dayTotal(DateTime(2026, 11, 9)), 3.00);
    });

    test('uses the price charged at each sale, not the current price', () {
      SalesService sales = stall();

      SaleRecord first =
          sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);
      sales.inventory.changePrice(productId: idAt(sales, 0), newPrice: 2.00);
      SaleRecord second =
          sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);

      expect(first.unitPrice, 1.50);
      expect(second.unitPrice, 2.00);
      expect(sales.dayTotal(day), 3.50);
    });

    test('is zero when nothing was sold', () {
      SalesService sales = stall();

      expect(sales.dayTotal(day), 0);
    });
  });
}
