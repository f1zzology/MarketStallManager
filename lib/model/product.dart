import 'restock.dart';
import 'stock_item.dart';

class Product {
  final String _id;
  final String _name;
  final int _priceInCents;
  final StockItem _stock;
  final List<Restock> _restocks;

  Product(this._id, this._name, num price, this._stock,
      [this._restocks = const []])
      : _priceInCents = centsFromMoney(price);

  String get id => _id;
  String get name => _name;
  int get price => _priceInCents;
  int get priceInCents => _priceInCents;
  double get priceInDollars => _priceInCents / 100;
  StockItem get stock => _stock;
  List<Restock> get restocks => _restocks;

  Product._copy({
    required String id,
    required String name,
    required int priceInCents,
    required StockItem stock,
    required List<Restock> restocks,
  })  : _id = id,
        _name = name,
        _priceInCents = priceInCents,
        _stock = stock,
        _restocks = restocks;

  Product withPrice(num newPrice) {
    int newPriceInCents = centsFromMoney(newPrice);
    return Product._copy(
      id: _id,
      name: _name,
      priceInCents: newPriceInCents,
      stock: _stock,
      restocks: _restocks,
    );
  }

  Product withStock(StockItem newStock) {
    return Product._copy(
      id: _id,
      name: _name,
      priceInCents: _priceInCents,
      stock: newStock,
      restocks: _restocks,
    );
  }

  Product withRestock(Restock newRestock) {
    List<Restock> newRestocks = List<Restock>.from(_restocks);
    newRestocks.add(newRestock);
    return Product._copy(
      id: _id,
      name: _name,
      priceInCents: _priceInCents,
      stock: _stock,
      restocks: newRestocks,
    );
  }
}

int centsFromMoney(num value) {
  if (value is int) {
    return value;
  }
  if (!value.isFinite) {
    throw ArgumentError('Money value must be finite');
  }
  return (value * 100).round();
}

String formatCents(int cents) {
  String sign = cents < 0 ? '-' : '';
  int absoluteCents = cents.abs();
  return '$sign${absoluteCents ~/ 100}.${(absoluteCents % 100).toString().padLeft(2, '0')}';
}
