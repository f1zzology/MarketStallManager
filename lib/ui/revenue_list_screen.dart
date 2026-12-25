import 'package:material_ui/material_ui.dart';

import '../model/sale_record.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import 'add_product_screen.dart';
import 'record_sale_screen.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_date_button.dart';
import 'shared/app_metric_card.dart';
import 'shared/app_outlined_card.dart';
import 'shared/app_section_header.dart';

class RevenueListScreen extends StatefulWidget {
  const RevenueListScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.onProducts,
    this.onLowStock,
  });

  final InventoryService inventory;
  final SalesService sales;
  final VoidCallback? onProducts;
  final VoidCallback? onLowStock;

  @override
  State<RevenueListScreen> createState() => _RevenueListScreenState();
}

class _RevenueListScreenState extends State<RevenueListScreen> {
  DateTime selectedDay = DateTime.now();

  String _formatMoney(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

  String _displayName(String name) {
    if (name == 'Coca-Cola Can') return 'Coke';
    if (name == 'Lays Chips') return 'Chips';
    return name;
  }

  void _pickDay() {
    showDatePicker(
      context: context,
      initialDate: selectedDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    ).then((picked) {
      if (picked != null && mounted) {
        setState(() => selectedDay = picked);
      }
    });
  }

  void _openAddProduct() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddProductScreen(
          inventory: widget.inventory,
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _openRecordSale() {
    Navigator.of(context)
        .push<DateTime>(
      MaterialPageRoute(
        builder: (_) => RecordSaleScreen(sales: widget.sales),
      ),
    )
        .then((recordedDate) {
      if (mounted) {
        setState(() {
          if (recordedDate != null) selectedDay = recordedDate;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final daySales = widget.sales.sales
        .where((sale) => widget.sales.isSameDay(sale.day, selectedDay))
        .toList();
    final totalCents = widget.sales.dayTotalInCents(selectedDay);
    final itemsSold = daySales.fold<int>(0, (sum, sale) => sum + sale.quantity);
    final productsSold = daySales.map((sale) => sale.productId).toSet().length;
    final averageCents =
        daySales.isEmpty ? 0 : (totalCents / daySales.length).round();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Daily Sales'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDateButton(
              date: selectedDay,
              onPressed: _pickDay,
              leadingIcon: Icons.keyboard_arrow_down,
            ),
            const SizedBox(height: 16),
            AppOutlinedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL REVENUE',
                    style: TextStyle(color: Colors.black),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _formatMoney(totalCents),
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${daySales.length} ${daySales.length == 1 ? 'sale' : 'sales'}',
                        style: const TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppMetricCard(
                    label: 'ITEMS SOLD',
                    value: '$itemsSold',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppMetricCard(
                    label: 'PRODUCTS',
                    value: '$productsSold',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppMetricCard(
                    label: 'AVG. SALE',
                    value: _formatMoney(averageCents),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const AppSectionHeader(label: 'SALES TODAY'),
            const SizedBox(height: 8),
            if (daySales.isEmpty)
              const AppOutlinedCard(
                child: Text('No sales recorded on this day'),
              ),
            for (final sale in daySales.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SaleTile(
                  sale: sale,
                  displayName: _displayName(sale.productName),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        lowStockCount: widget.inventory.lowStockProducts().length,
        onAddProduct: _openAddProduct,
        onSell: _openRecordSale,
        onTap: (index) {
          if (index == 0) {
            widget.onProducts?.call();
          } else if (index == 2) {
            widget.onLowStock?.call();
          }
        },
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.sale, required this.displayName});

  final SaleRecord sale;
  final String displayName;

  String _money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

  String _time(DateTime day) {
    final hour = day.hour.toString().padLeft(2, '0');
    final minute = day.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return AppOutlinedCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${sale.quantity} x ${_money(sale.unitPriceInCents)} · ${_time(sale.day)}',
                  style: const TextStyle(color: Colors.black),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            _money(sale.totalInCents),
            style: const TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }
}
