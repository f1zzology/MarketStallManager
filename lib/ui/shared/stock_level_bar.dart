import 'package:material_ui/material_ui.dart';

class StockLevelBar extends StatelessWidget {
  const StockLevelBar({
    super.key,
    required this.quantity,
    required this.capacity,
    this.height = 6,
    this.isLow = false,
  });

  final int quantity;
  final int capacity;
  final double height;
  final bool isLow;

  @override
  Widget build(BuildContext context) {
    double ratio = 0;
    if (capacity > 0) {
      ratio = (quantity / capacity).clamp(0.0, 1.0);
    }

    Color fillColor = Colors.green;
    if (isLow) {
      fillColor = Colors.red;
    }

    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(height),
      ),
      clipBehavior: Clip.hardEdge,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: ratio,
        child: Container(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(height),
          ),
        ),
      ),
    );
  }
}
