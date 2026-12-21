import 'package:material_ui/material_ui.dart';

class StockLevelBar extends StatelessWidget {
  const StockLevelBar({
    super.key,
    required this.quantity,
    required this.capacity,
    this.height = 6,
  });

  final int quantity;
  final int capacity;
  final double height;

  @override
  Widget build(BuildContext context) {
    double ratio = 0;
    if (capacity > 0) {
      ratio = (quantity / capacity).clamp(0.0, 1.0);
    }

    return Container(
      width: 120,
      height: height,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: ratio,
        child: Container(color: Colors.grey.shade700),
      ),
    );
  }
}
