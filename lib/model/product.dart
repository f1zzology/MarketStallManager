import 'restock.dart';
import 'stock_item.dart';

class Product {
  final String _id;
  final String _name;
  final double _price;
  final StockItem _stock;
  final List<Restock> _restocks;

  Product(this._id, this._name, this._price, this._stock,
      [this._restocks = const []]);

  String get id => _id;
  String get name => _name;
  double get price => _price;
  StockItem get stock => _stock;
  List<Restock> get restocks => _restocks;

  Product._copy({
    required String id,
    required String name,
    required double price,
    required StockItem stock,
    required List<Restock> restocks,
  })  : _id = id,
        _name = name,
        _price = price,
        _stock = stock,
        _restocks = restocks;

  Product withPrice(double newPrice) {
    return Product._copy(
      id: _id,
      name: _name,
      price: newPrice,
      stock: _stock,
      restocks: _restocks,
    );
  }

  Product withStock(StockItem newStock) {
    return Product._copy(
      id: _id,
      name: _name,
      price: _price,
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
      price: _price,
      stock: _stock,
      restocks: newRestocks,
    );
  }
}
