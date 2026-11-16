class StockItem {
  final int _quantity;
  final int _lowStockThreshold;

  StockItem(this._lowStockThreshold, [this._quantity = 0]);

  int get quantity => _quantity;
  int get lowStockThreshold => _lowStockThreshold;

  bool get isLowStock => _quantity <= _lowStockThreshold;

  StockItem withQuantity(int newQuantity) {
    return StockItem(_lowStockThreshold, newQuantity);
  }
}
