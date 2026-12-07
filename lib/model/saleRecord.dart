class Salerecord {
  final DateTime _day;
  final String _productId;
  final int _quantity;
  final double _unitPrice;

  Salerecord(this._day, this._productId, this._quantity, this._unitPrice);

  DateTime get day => _day;
  String get productId => _productId;
  int get quantity => _quantity;
  double get unitPrice => _unitPrice;

  double get total => _quantity * _unitPrice;
}
