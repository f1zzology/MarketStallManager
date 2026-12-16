import 'product.dart';

class SaleRecord {
  final DateTime _day;
  final String _productId;
  final String _productName;
  final int _quantity;
  final int _unitPriceInCents;

  SaleRecord(
    this._day,
    this._productId,
    this._productName,
    this._quantity,
    num unitPrice,
  ) : _unitPriceInCents = centsFromMoney(unitPrice);

  DateTime get day => _day;
  String get productId => _productId;
  String get productName => _productName;
  int get quantity => _quantity;
  int get unitPrice => _unitPriceInCents;
  int get unitPriceInCents => _unitPriceInCents;
  double get unitPriceInDollars => _unitPriceInCents / 100;
  int get total => _quantity * _unitPriceInCents;
  int get totalInCents => total;
  double get totalInDollars => total / 100;
}
