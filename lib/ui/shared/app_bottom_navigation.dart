import 'package:material_ui/material_ui.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onAddProduct,
    this.onSell,
    this.lowStockCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onAddProduct;
  final VoidCallback? onSell;
  final int lowStockCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.black12),
            ),
          ),
          padding: const EdgeInsets.only(top: 6, bottom: 6, left: 4, right: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _NavTab(
                  icon: Icons.inventory_2_outlined,
                  label: 'Products',
                  isActive: currentIndex == 0,
                  onTap: () {
                    onTap(0);
                  },
                ),
              ),
              Expanded(
                child: _NavTab(
                  icon: Icons.warning_amber_outlined,
                  label: 'Low stock',
                  isActive: currentIndex == 2,
                  badge: lowStockCount,
                  onTap: () {
                    onTap(2);
                  },
                ),
              ),
              Expanded(
                child: _AddButton(onTap: onAddProduct),
              ),
              Expanded(
                child: _NavTab(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Sell',
                  isActive: false,
                  onTap: onSell,
                ),
              ),
              Expanded(
                child: _NavTab(
                  icon: Icons.bar_chart,
                  label: 'Revenue',
                  isActive: currentIndex == 1,
                  onTap: () {
                    onTap(1);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    Color color = Colors.black54;
    FontWeight weight = FontWeight.w600;
    if (isActive) {
      color = Colors.black;
      weight = FontWeight.w800;
    }

    Widget iconWidget = Icon(
      icon,
      size: 21,
      color: color,
    );

    if (badge > 0) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          iconWidget,
          Positioned(
            top: -5,
            right: -10,
            child: Container(
              constraints: const BoxConstraints(minWidth: 15),
              height: 15,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Text(
                '$badge',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconWidget,
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: weight,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add,
                size: 26,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Add product',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
