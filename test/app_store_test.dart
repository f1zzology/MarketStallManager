import 'package:flutter_test/flutter_test.dart';

import 'package:market_stall_manager/store/app_store.dart';

void main() {
  test('addProduct saves the product', () {
    final store = AppStore();

    final product = store.addProduct(
      name: 'Coca-Cola Can',
      capacity: 40,
      price: 1.50,
    );

    expect(store.products, [product]);
    expect(product.priceInCents, 150);
  });

  test('sell takes stock and saves the sale', () {
    final store = AppStore();
    final product = store.addProduct(
      name: 'Coca-Cola Can',
      capacity: 40,
      price: 1.50,
    );
    final day = DateTime(2026, 12, 20);
    store.restock(productId: product.id, quantity: 5, day: day);

    store.sell(productId: product.id, quantity: 2, day: day);

    expect(store.product(product.id)?.stock.quantity, 3);
    expect(store.sales.length, 1);
    expect(store.sales.first.quantity, 2);
    expect(store.dayTotalInCents(day), 300);
    expect(() {
      store.sales.clear();
    }, throwsUnsupportedError);
  });

  test('bestDay finds the day with the most money', () {
    final store = AppStore();
    expect(store.bestDay(), isNull);
    expect(store.bestDayTotalInCents(), 0);

    final product = store.addProduct(
      name: 'Coca-Cola Can',
      capacity: 40,
      price: 1.50,
    );
    final dayOne = DateTime(2026, 12, 19);
    final dayTwo = DateTime(2026, 12, 20);
    store.restock(productId: product.id, quantity: 10, day: dayOne);
    store.sell(productId: product.id, quantity: 1, day: dayOne);
    store.sell(productId: product.id, quantity: 2, day: dayTwo);

    expect(store.bestDay(), dayTwo);
    expect(store.bestDayTotalInCents(), 300);
  });

  test('lowStockIds lists products at or below the warning line', () {
    final store = AppStore();
    final full = store.addProduct(name: 'Full', capacity: 10, price: 1.00);
    final empty = store.addProduct(name: 'Empty', capacity: 10, price: 1.00);
    store.restock(productId: full.id, quantity: 10, day: DateTime.now());

    expect(store.lowStockIds, [empty.id]);
  });
}
