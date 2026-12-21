import 'package:material_ui/material_ui.dart';

import '../model/sale_record.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import 'shared/app_bottom_navigation.dart';
import 'shared/app_button.dart';

class RevenueListScreen extends StatefulWidget {
  const RevenueListScreen({super.key, required this.inventory, required this.sales, this.onProducts});

  final InventoryService inventory;
  final SalesService sales;
  final VoidCallback? onProducts;

  @override
  State<RevenueListScreen> createState() => _RevenueListScreenState();
}

class _RevenueListScreenState extends State<RevenueListScreen> {
  late DateTime selectedDay;

  @override
  void initState() {
    super.initState();
    selectedDay = DateTime.now();
  }

  String _formatMoney(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

  String _formatDate(DateTime day) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${day.day} ${months[day.month - 1]} ${day.year}';
  }

  String _displayName(String name) {
    if (name == 'Coca-Cola Can') return 'Coke';
    if (name == 'Lays Chips') return 'Chips';
    return name;
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => selectedDay = picked);
    }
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
      appBar: AppBar(
        title: const Text('Daily Sales'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: AppButton(
              label: 'Sales',
              variant: AppButtonVariant.outlined,
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton(
              onPressed: _pickDay,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.keyboard_arrow_down),
                  Expanded(
                    child: Text(
                      _formatDate(selectedDay),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Icon(Icons.calendar_today_outlined),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: const BorderSide(color: Colors.grey),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL REVENUE',
                      style: TextStyle(color: Colors.black54),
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
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'ITEMS SOLD',
                    value: '$itemsSold',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryCard(
                    label: 'PRODUCTS',
                    value: '$productsSold',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryCard(
                    label: 'AVG. SALE',
                    value: _formatMoney(averageCents),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'SALES TODAY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            if (daySales.isEmpty)
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: Colors.grey),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No sales recorded on this day'),
                ),
              ),
            for (final sale in daySales.reversed) ...[
              _SaleTile(
                  sale: sale, displayName: _displayName(sale.productName)),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            widget.onProducts?.call();
          }
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: Colors.grey),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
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
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: Colors.grey),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                    style: const TextStyle(color: Colors.black54),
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
      ),
    );
  }
}
