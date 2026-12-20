import '../model/product.dart';
import 'app_store.dart';

AppStore seedStore() {
  AppStore store = AppStore();
  DateTime day = DateTime.now();

  Product coke = store.addProduct(
    name: 'Coca-Cola Can',
    capacity: 40,
    price: 1.50,
  );
  Product chips = store.addProduct(
    name: 'Lays Chips',
    capacity: 24,
    price: 2.00,
  );
  store.addProduct(
    name: 'Water Bottle',
    capacity: 30,
    price: 1.00,
  );

  store.restock(productId: coke.id, quantity: 8, day: day);
  store.restock(productId: chips.id, quantity: 2, day: day);
  return store;
}
