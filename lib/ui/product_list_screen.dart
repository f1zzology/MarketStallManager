import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import 'add_product_screen.dart';
import 'product_detail_screen.dart';
import 'record_sale_screen.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_section_header.dart';
import 'shared/product_tile.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.inventory,
    this.sales,
    this.onRevenue,
    this.onLowStock,
  });

  final InventoryService inventory;
  final SalesService? sales;
  final VoidCallback? onRevenue;
  final VoidCallback? onLowStock;

  @override
  State<ProductListScreen> createState() {
    return _ProductListScreenState();
  }
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _searchText = '';

  void _openAddProduct() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => AddProductScreen(
          inventory: widget.inventory,
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openRecordSale() {
    SalesService? sales = widget.sales;
    if (sales == null) return;
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => RecordSaleScreen(sales: sales),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  String _formatLongDate(DateTime day) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${day.day} ${months[day.month - 1]} ${day.year}';
  }

  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = widget.inventory.products;
    String query = _searchText.trim().toLowerCase();

    List<Product> shownProducts = [];
    for (Product product in allProduct) {
      if (query == '' || product.name.toLowerCase().contains(query)) {
        shownProducts.add(product);
      }
    }

    String heading = 'ALL PRODUCTS (${shownProducts.length})';
    if (query != '') {
      heading = 'SEARCH RESULTS (${shownProducts.length})';
    }

    int totalUnits = 0;
    for (Product product in allProduct) {
      totalUnits += product.stock.quantity;
    }
    int lowStockCount = widget.inventory.lowStockProducts().length;
    int todayCents = 0;
    SalesService? sales = widget.sales;
    if (sales != null) {
      todayCents = sales.dayTotalInCents(DateTime.now());
    }

    List<Widget> productTiles = [];
    for (Product product in shownProducts) {
      productTiles.add(
        ProductTile(
          name: product.name,
          priceInCents: product.priceInCents,
          quantity: product.stock.quantity,
          capacity: product.stock.capacity,
          isLowStock: product.stock.isLowStock,
          onTap: () {
            Navigator.of(context)
                .push(
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  inventory: widget.inventory,
                  productId: product.id,
                  onChanged: () {
                    if (mounted) setState(() {});
                  },
                ),
              ),
            )
                .then((_) {
              if (mounted) setState(() {});
            });
          },
        ),
      );
      productTiles.add(const SizedBox(height: 8));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _BrandHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SummaryCard(
                      todayCents: todayCents,
                      totalUnits: totalUnits,
                      lowStockCount: lowStockCount,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0x0F000000),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search,
                                  size: 18,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    onChanged: (value) {
                                      setState(() {
                                        _searchText = value;
                                      });
                                    },
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Search products',
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const _SquareIconButton(icon: Icons.filter_list),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _formatLongDate(DateTime.now()),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppSectionHeader(label: heading),
                    const SizedBox(height: 8),
                    if (shownProducts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No products found',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: productTiles,
                      ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap a product to open its detail screen',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        lowStockCount: lowStockCount,
        onAddProduct: _openAddProduct,
        onSell: _openRecordSale,
        onTap: (index) {
          if (index == 1) {
            widget.onRevenue?.call();
          } else if (index == 2) {
            widget.onLowStock?.call();
          }
        },
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.black12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 22,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'STALL',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.todayCents,
    required this.totalUnits,
    required this.lowStockCount,
  });

  final int todayCents;
  final int totalUnits;
  final int lowStockCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "TODAY'S REVENUE",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '\$${formatCents(todayCents)}',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SummaryChip(label: 'On shelf: $totalUnits'),
              _SummaryChip(label: 'Low stock: $lowStockCount'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x0F000000),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
  });

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 18,
        color: Colors.black,
      ),
    );
  }
}
