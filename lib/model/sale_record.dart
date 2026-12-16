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
    this._unitPriceInCents,
  );

  DateTime get day => _day;
  String get productId => _productId;
  String get productName => _productName;
  int get quantity => _quantity;
  int get unitPriceInCents => _unitPriceInCents;
  int get totalInCents => _quantity * _unitPriceInCents;
}
