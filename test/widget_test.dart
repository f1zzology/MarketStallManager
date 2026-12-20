import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/product_list_screen.dart';

void main() {
  testWidgets('the list shows the sample products', (tester) async {
    final store = seedStore();
    await tester.pumpWidget(
      MaterialApp(home: ProductListScreen(store: store)),
    );

    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('\$1.50'), findsOneWidget);
    expect(find.text('8/40 in stock'), findsOneWidget);
    expect(find.text('Water Bottle'), findsOneWidget);
  });
}
