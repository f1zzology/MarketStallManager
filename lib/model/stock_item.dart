class StockItem {
  final int _capacity;
  final int _quantity;
  final int _lowStockPercentage;

  StockItem(
    this._capacity, {
    int quantity = 0,
    int lowStockPercentage = 30,
  })  : _quantity = quantity,
        _lowStockPercentage = lowStockPercentage;

  int get capacity => _capacity;
  int get quantity => _quantity;
  int get lowStockPercentage => _lowStockPercentage;
  int get lowStockThreshold {
    final int percentageLine = (_capacity * _lowStockPercentage / 100).ceil();
    return percentageLine < _capacity ? percentageLine : _capacity - 1;
  }

  bool get isLowStock => _quantity <= lowStockThreshold;

  StockItem withQuantity(int newQuantity) {
    return StockItem(
      _capacity,
      quantity: newQuantity,
      lowStockPercentage: _lowStockPercentage,
    );
  }

  StockItem withLowStockPercentage(int lowStockPercentage) {
    return StockItem(
      _capacity,
      quantity: _quantity,
      lowStockPercentage: lowStockPercentage,
    );
  }
}
