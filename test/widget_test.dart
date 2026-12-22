import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:market_stall_manager/store/seed_data.dart';
import 'package:market_stall_manager/ui/add_product_screen.dart';
import 'package:market_stall_manager/ui/edit_product_screen.dart';
import 'package:market_stall_manager/ui/product_list_screen.dart';

void main() {
  testWidgets('the list shows the sample products', (tester) async {
    final inventory = seedInventory();
    await tester.pumpWidget(
      MaterialApp(home: ProductListScreen(inventory: inventory)),
    );

    expect(find.text('ALL PRODUCTS (3)'), findsOneWidget);
    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('\$1.50'), findsOneWidget);
    expect(find.text('8 of 40 on shelf · 20%'), findsOneWidget);
    expect(find.text('LOW STOCK'), findsNWidgets(3));
    expect(find.text('Water Bottle'), findsOneWidget);
    expect(find.text('Sell'), findsNothing);
    expect(find.text('Record Sale'), findsNothing);
    expect(find.text('+  Add product'), findsOneWidget);
  });

  testWidgets('default add product values can be saved', (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(
        home: AddProductScreen(inventory: inventory),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(inventory.products.length, 4);
    expect(inventory.findByName('Coke'), isNotNull);
  });

  testWidgets('editing a field clears a previous validation error',
      (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(
        home: AddProductScreen(inventory: inventory),
      ),
    );

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Price',
      ),
      '0',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(
      find.text('Product price must be greater than zero'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Price',
      ),
      '2.00',
    );
    await tester.pump();

    expect(
      find.text('Product price must be greater than zero'),
      findsNothing,
    );
  });

  testWidgets('invalid cents do not partially save an edit', (tester) async {
    final inventory = seedInventory();
    final product = inventory.products.first;

    await tester.pumpWidget(
      MaterialApp(
        home: EditProductScreen(inventory: inventory, product: product),
      ),
    );

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Product name',
      ),
      'Changed name',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Price',
      ),
      '0.001',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(
        find.text('Product price must be at least one cent'), findsOneWidget);
    expect(inventory.findById(product.id)?.name, 'Coca-Cola Can');
  });
}
