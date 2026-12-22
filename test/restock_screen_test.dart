import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/restock_screen.dart';

void main() {
  testWidgets('confirming a restock updates stock and history',
      (tester) async {
    final inventory = seedInventory();
    final product = inventory.products.first;

    await tester.pumpWidget(
      MaterialApp(
        home: RestockScreen(inventory: inventory, productId: product.id),
      ),
    );

    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('8 of 40 on shelf'), findsOneWidget);

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Quantity received',
      ),
      '24',
    );
    await tester.pump();

    expect(find.text('8 + 24 = 32 of 40'), findsOneWidget);
    expect(find.text('Fits shelf'), findsOneWidget);

    await tester.tap(find.text('Confirm restock'));
    await tester.pumpAndSettle();

    final updated = inventory.findById(product.id);
    expect(updated?.stock.quantity, 32);
    expect(updated?.restocks.length, 2);
  });

  testWidgets('over capacity shows error and fill shelf sets max',
      (tester) async {
    final inventory = seedInventory();
    final product = inventory.products.first;

    await tester.pumpWidget(
      MaterialApp(
        home: RestockScreen(inventory: inventory, productId: product.id),
      ),
    );

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Quantity received',
      ),
      '40',
    );
    await tester.pump();

    expect(find.text('8 + 40 = 48 of 40'), findsOneWidget);
    expect(find.text('Over capacity by 8'), findsOneWidget);

    await tester.tap(find.text('Confirm restock'));
    await tester.pump();

    expect(
      find.text(
        'Restocking would exceed shelf capacity of 40 for "Coca-Cola Can"',
      ),
      findsOneWidget,
    );
    expect(inventory.findById(product.id)?.stock.quantity, 8);

    await tester.tap(find.text('fill shelf'));
    await tester.pump();

    expect(find.text('8 + 32 = 40 of 40'), findsOneWidget);
    expect(
      find.text(
        'Restocking would exceed shelf capacity of 40 for "Coca-Cola Can"',
      ),
      findsNothing,
    );
  });

  testWidgets('a missing product shows the fallback', (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(
        home: RestockScreen(inventory: inventory, productId: 'missing'),
      ),
    );

    expect(find.text('Product not found'), findsOneWidget);
  });
}
