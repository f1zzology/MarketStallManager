import 'package:material_ui/material_ui.dart';

import '../../model/product.dart';
import 'stock_level_bar.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.name,
    required this.priceInCents,
    required this.quantity,
    required this.capacity,
    required this.isLowStock,
    this.onTap,
    this.trailing,
  });

  final String name;
  final int priceInCents;
  final int quantity;
  final int capacity;
  final bool isLowStock;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    int percent = 0;
    if (capacity > 0) {
      percent = ((quantity / capacity).clamp(0.0, 1.0) * 100).round();
    }

    List<Widget> rightChildren = [];
    rightChildren.add(
      Text(
        '\$${formatCents(priceInCents)}',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Colors.black,
        ),
      ),
    );
    if (isLowStock) {
      rightChildren.add(const SizedBox(height: 6));
      rightChildren.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            border: Border.all(color: Colors.red.shade200),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'LOW STOCK',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.red,
            ),
          ),
        ),
      );
    }
    Widget? trailingWidget = trailing;
    if (trailingWidget != null) {
      rightChildren.add(const SizedBox(height: 6));
      rightChildren.add(trailingWidget);
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  size: 20,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$quantity of $capacity on shelf · $percent%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StockLevelBar(
                      quantity: quantity,
                      capacity: capacity,
                      isLow: isLowStock,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: rightChildren,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
