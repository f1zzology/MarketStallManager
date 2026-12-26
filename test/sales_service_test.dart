import 'package:market_stall_manager/model/sale_record.dart';
import 'package:market_stall_manager/model/product.dart';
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
      expect(sale.unitPriceInCents, 150);
      expect(sale.totalInCents, 450);
      expect(sale.productName, 'Coca-Cola Can');
      expect(sales.sales.length, 1);
      expect(sales.inventory.findById(idAt(sales, 0))!.stock.quantity, 7);
      expect(sales.dayTotalInCents(day), 450);
    });

    test('keeps the product name after the product is deleted', () {
      SalesService sales = stall();
      String id = idAt(sales, 0);

      SaleRecord sale = sales.sell(productId: id, quantity: 3, day: day);
      sales.inventory.deleteProduct(productId: id);

      expect(sales.inventory.findById(id), isNull);
      expect(sale.productName, 'Coca-Cola Can');
      expect(sales.sales.single.productName, 'Coca-Cola Can');
      expect(sales.dayTotalInCents(day), 450);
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
      expect(sales.dayTotalInCents(day), 0);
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
      int before = sales.dayTotalInCents(day);

      expect(
        () => sales.sell(productId: idAt(sales, 0), quantity: 99, day: day),
        throwsException,
      );

      expect(sales.dayTotalInCents(day), before);
      expect(sales.sales.length, 1);
    });
  });

  group('dayTotal', () {
    test('uses exact integer cents for fractional-dollar sales', () {
      InventoryService inventory = InventoryService();
      inventory.addProduct(
        name: 'Item A',
        price: 1.10,
        shelfCapacity: 20,
      );
      inventory.restock(
        productId: inventory.products.single.id,
        quantity: 10,
        day: day,
      );
      SalesService sales = SalesService(inventory);

      for (int i = 0; i < 10; i++) {
        sales.sell(
          productId: inventory.products.single.id,
          quantity: 1,
          day: day,
        );
      }

      expect(sales.dayTotalInCents(day), 1100);
      expect(sales.formatDayTotal(day), '11.00');

      InventoryService secondInventory = InventoryService();
      secondInventory.addProduct(
        name: 'Item B',
        price: 1.00,
        shelfCapacity: 20,
      );
      secondInventory.restock(
        productId: secondInventory.products.single.id,
        quantity: 11,
        day: nextDay,
      );
      SalesService secondSales = SalesService(secondInventory);
      for (int i = 0; i < 11; i++) {
        secondSales.sell(
          productId: secondInventory.products.single.id,
          quantity: 1,
          day: nextDay,
        );
      }

      expect(secondSales.dayTotalInCents(nextDay), 1100);
    });

    test('identifies equal-revenue days as the same best total', () {
      InventoryService inventory = InventoryService();
      Product firstProduct = inventory.addProduct(
        name: 'One Ten',
        price: 1.10,
        shelfCapacity: 20,
      );
      Product secondProduct = inventory.addProduct(
        name: 'One Dollar',
        price: 1.00,
        shelfCapacity: 20,
      );
      inventory.restock(
        productId: firstProduct.id,
        quantity: 10,
        day: day,
      );
      inventory.restock(
        productId: secondProduct.id,
        quantity: 11,
        day: nextDay,
      );
      SalesService sales = SalesService(inventory);

      for (int i = 0; i < 10; i++) {
        sales.sell(productId: firstProduct.id, quantity: 1, day: day);
      }
      for (int i = 0; i < 11; i++) {
        sales.sell(productId: secondProduct.id, quantity: 1, day: nextDay);
      }

      expect(sales.dayTotalInCents(day), sales.dayTotalInCents(nextDay));
      expect(sales.dayTotalInCents(day), 1100);
      expect(sales.bestDayTotal(), 1100);
    });

    test('only counts sales from that day', () {
      SalesService sales = stall();
      sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 2, day: nextDay);

      expect(sales.dayTotalInCents(day), 150);
      expect(sales.dayTotalInCents(nextDay), 400);
    });

    test('sums sales of different products on the same day', () {
      SalesService sales = stall();
      sales.sell(productId: idAt(sales, 0), quantity: 2, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 1, day: day);

      expect(sales.dayTotalInCents(day), 500);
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

      expect(sales.dayTotalInCents(DateTime(2026, 11, 9)), 300);
    });

    test('uses the price charged at each sale, not the current price', () {
      SalesService sales = stall();

      SaleRecord first =
          sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);
      sales.inventory.changePrice(productId: idAt(sales, 0), newPrice: 2.00);
      SaleRecord second =
          sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);

      expect(first.unitPriceInCents, 150);
      expect(second.unitPriceInCents, 200);
      expect(sales.dayTotalInCents(day), 350);
    });

    test('is zero when nothing was sold', () {
      SalesService sales = stall();

      expect(sales.dayTotalInCents(day), 0);
    });
  });

  group('revenue summaries', () {
    test('totalRevenue sums every sale', () {
      SalesService sales = stall();

      expect(sales.totalRevenueInCents, 0);
      expect(sales.totalRevenueInDollars, 0);

      sales.sell(productId: idAt(sales, 0), quantity: 3, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 2, day: nextDay);

      expect(sales.totalRevenueInCents, 850);
      expect(sales.totalRevenueInDollars, 8.5);
    });

    test('revenueByDay groups totals under each date', () {
      SalesService sales = stall();

      expect(sales.revenueByDay(), isEmpty);

      sales.sell(productId: idAt(sales, 0), quantity: 2, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 1, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 1, day: nextDay);

      Map<DateTime, int> totals = sales.revenueByDay();

      expect(totals.length, 2);
      expect(totals[DateTime(2026, 11, 9)], 500);
      expect(totals[DateTime(2026, 11, 10)], 200);
    });

    test('bestDay returns null when nothing was sold', () {
      SalesService sales = stall();

      expect(sales.bestDay(), isNull);
      expect(sales.bestSalesDay(), isNull);
      expect(sales.bestDayTotal(), 0);
      expect(sales.bestSalesDayTotalCents(), 0);
    });

    test('bestDay picks the day with the highest total', () {
      SalesService sales = stall();
      sales.sell(productId: idAt(sales, 0), quantity: 1, day: day);
      sales.sell(productId: idAt(sales, 1), quantity: 2, day: nextDay);

      expect(sales.bestDay(), DateTime(2026, 11, 10));
      expect(sales.bestSalesDay(), DateTime(2026, 11, 10));
      expect(sales.bestDayTotal(), 400);
      expect(sales.bestSalesDayTotalCents(), 400);
    });
  });
}
