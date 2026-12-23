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

  testWidgets('search filters products by name', (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(home: ProductListScreen(inventory: inventory)),
    );

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Search products',
      ),
      'LAY',
    );
    await tester.pump();

    expect(find.text('SEARCH RESULTS (1)'), findsOneWidget);
    expect(find.text('Lays Chips'), findsOneWidget);
    expect(find.text('Coca-Cola Can'), findsNothing);
    expect(find.text('Water Bottle'), findsNothing);

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Search products',
      ),
      'nothing',
    );
    await tester.pump();

    expect(find.text('SEARCH RESULTS (0)'), findsOneWidget);
    expect(find.text('No products found'), findsOneWidget);

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Search products',
      ),
      '',
    );
    await tester.pump();

    expect(find.text('ALL PRODUCTS (3)'), findsOneWidget);
    expect(find.text('Lays Chips'), findsOneWidget);
    expect(find.text('Coca-Cola Can'), findsOneWidget);
    expect(find.text('Water Bottle'), findsOneWidget);
  });

  testWidgets('a product added from the list appears on the list',
      (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(home: ProductListScreen(inventory: inventory)),
    );

    await tester.ensureVisible(find.text('+  Add product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+  Add product'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Product name',
      ),
      'Chips',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Price',
      ),
      '2.00',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Shelf capacity',
      ),
      '24',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('ALL PRODUCTS (4)'), findsOneWidget);
    expect(find.text('Chips'), findsOneWidget);
  });

  testWidgets('a new product saves with name, price and shelf capacity',
      (tester) async {
    final inventory = seedInventory();

    await tester.pumpWidget(
      MaterialApp(
        home: AddProductScreen(inventory: inventory),
      ),
    );

    expect(find.text('Product ID'), findsNothing);
    expect(find.text('Low stock threshold'), findsNothing);

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Product name',
      ),
      'Potato Chips',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Price',
      ),
      '2.50',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Shelf capacity',
      ),
      '24',
    );
    await tester.pump();

    expect(find.text('Low-stock warning: 8 units or fewer'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final added = inventory.findByName('Potato Chips');
    expect(inventory.products.length, 4);
    expect(added?.priceInCents, 250);
    expect(added?.stock.capacity, 24);
    expect(added?.stock.quantity, 0);
  });

  testWidgets('a duplicate product name shows the service error',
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
            widget is TextField &&
            widget.decoration?.labelText == 'Product name',
      ),
      'Coca-Cola Can',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'Price',
      ),
      '2.00',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Shelf capacity',
      ),
      '40',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(
      find.text('A product named "Coca-Cola Can" already exists'),
      findsOneWidget,
    );
    expect(inventory.products.length, 3);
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
            widget is TextField &&
            widget.decoration?.labelText == 'Product name',
      ),
      'New Product',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Shelf capacity',
      ),
      '24',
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
