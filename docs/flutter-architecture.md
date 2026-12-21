# Flutter architecture

A plain-English map of how the app is wired, so both of us know where code
goes and what we may call.

## The big picture

```text
Screen  ──calls──▶  Service  ──creates──▶  Model
```

- **Model** (`lib/model/`): plain data classes with no Flutter in them —
  `Product`, `StockItem`, `Restock`, `SaleRecord`. `formatCents` also lives here.
- **Service** (`lib/service/`): all business rules and validation, already
  tested. `InventoryService` owns products and stock; `SalesService` owns sales
  and revenue. Screens receive the shared `inventory` (and `sales` when needed)
  through their constructor.
- **Seed data** (`lib/store/seed_data.dart`): sample products until persistence
  lands.
- **Shared widgets** (`lib/ui/shared/`): small reusable widgets used across
  screens (`AppButton`, `AppTextField`, `ProductTile`, `StockLevelBar`,
  `ErrorBanner`, `AppBottomNavigation`). They take plain values, not models or
  services.
- **Screens** (`lib/ui/`): Flutter widgets, one file per screen. Hold product
  **ids** (`String`), not `Product` objects, because every change replaces the
  `Product` with a new object.
- **`lib/main.dart`** creates `inventory` via `seedInventory()`, creates
  `SalesService(inventory)`, and starts the app with `MaterialApp`.

## Folders and owners

`[A]` = you, `[B]` = teammate. Do not edit the other person's files.

```text
lib/
├── main.dart                  entry point: MaterialApp + seedInventory()              [B]
├── model/                     data classes, formatCents — frozen                      [ask first]
├── service/                   rules and validation — frozen                          [ask first]
├── store/
│   └── seed_data.dart         demo data until persistence lands                      [A]
└── ui/
    ├── shared/                reusable widgets (plain values, no services)           [A]
    ├── product_list_screen.dart       UI done (no logic yet)                         [A]
    ├── product_detail_screen.dart     next                                           [A]
    ├── product_form_screen.dart       to add                                         [B]
    ├── delete_product_dialog.dart     to add                                         [B]
    ├── restock_screen.dart            to add                                         [B]
    ├── low_stock_screen.dart          to add                                         [B]
    ├── sell_screen.dart               to add                                         [B]
    └── daily_sales_screen.dart        to add                                         [B]
```

Keep one file per screen in `lib/ui/`. Shared widgets live in `lib/ui/shared/`.

## Service API used by screens

### `InventoryService`

| Call | Returns / effect | Used by |
| --- | --- | --- |
| `products` | `List<Product>`, unmodifiable, in the order added | ProductList, Sell |
| `findById(id)` | `Product?` for that id | Detail, Form, Restock |
| `lowStockProducts()` | `List<Product>` at or below their warn line | LowStock |
| `addProduct(name:, price:, shelfCapacity:)` | new product, price in dollars | Form |
| `changePrice(productId:, newPrice:)` | change price only (name and capacity are locked) | Form |
| `deleteProduct(productId:)` | remove product (past sales stay) | Delete dialog |
| `restock(productId:, quantity:, day:)` | add stock, record the delivery | Restock |

### `SalesService`

| Call | Returns / effect | Used by |
| --- | --- | --- |
| `sales` | `List<SaleRecord>`, oldest first | DailySales |
| `sell(productId:, quantity:, day:)` | take stock and record the sale in one step | Sell |
| `dayTotalInCents(day)` | `int` cents sold on that calendar day | DailySales |
| `bestDay()` | `DateTime?` — the day with the most money, null if no sales | DailySales (later) |
| `bestDayTotal()` | `int` cents made on the best day, 0 if no sales | DailySales (later) |

### Rules that come with the API

- **Money:** writes take dollars as `double` (e.g. `1.50`); reads give cents as
  `int` (`priceInCents`, `totalInCents`, `dayTotalInCents`). Show money with
  `'\$${formatCents(cents)}'`.
- **Errors:** invalid input throws an `Exception` with a readable message
  (duplicate name, price below one cent, restocking past capacity, selling more
  than stock). Nothing changes when it throws. Screens wrap the call in
  `try`/`catch` and show the message, e.g. in an `ErrorBanner` or `SnackBar`.
- **Low stock:** the warn line is derived from each product's capacity —
  `product.stock.lowStockThreshold` and `product.stock.isLowStock`. Percentage
  is 30% by default and is not typed by the owner.
- **Sales survive deletion:** `SaleRecord` copied the name and price at sale
  time, so history is not rewritten when a product changes or is deleted.

## How a screen works

A screen that only shows data is a `StatelessWidget` with a short `build`:

```dart
class SomeScreen extends StatelessWidget {
  const SomeScreen({super.key, required this.inventory});

  final InventoryService inventory;

  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = inventory.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Some screen')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            for (Product product in allProduct)
              ListTile(
                title: Text(product.name),
              ),
          ],
        ),
      ),
    );
  }
}
```

- Screens that need sales (like `SellScreen` and `DailySalesScreen`) take
  `required this.sales` (`SalesService`).
- Always pass the **same** `inventory` instance into `SalesService(inventory)`
  and into every screen so they share the same data.
- Wrap service writes in `try`/`catch` and show the error message instead of
  crashing.

## Tests

- `test/inventory_service_test.dart` & `test/sales_service_test.dart` — unit tests for the services.
- `test/widget_test.dart` — widget tests; pump `MaterialApp(home: ProductListScreen(inventory: inventory))`.
- `flutter test` runs everything; `flutter analyze` checks lints.

## Order of work

1. Teammate: `ProductFormScreen`. You: add the button that opens it from
   `ProductListScreen`. Result: add a product and see it in the list.
2. You: `ProductDetailScreen`.
3. Teammate: `RestockScreen`, `LowStockScreen`.
4. Teammate: `SellScreen`, `DailySalesScreen`.
5. You: persistence once the screens work in memory.
