class SaleRecord {
  final DateTime _day;
  final String _productId;
  final String _productName;
  final int _quantity;
  final double _unitPrice;

  SaleRecord(
    this._day,
    this._productId,
    this._productName,
    this._quantity,
    this._unitPrice,
  );

  DateTime get day => _day;
  String get productId => _productId;
  String get productName => _productName;
  int get quantity => _quantity;
  double get unitPrice => _unitPrice;

  double get total => _quantity * _unitPrice;
}
