
# Market Stall Manager

A small offline Flutter app for a market stall, written in Dart. It keeps a
product catalogue, stock levels, delivery history and daily sales in memory.
Nothing uses the network: beyond Flutter itself, the app only uses
`material_ui` for widgets and `uuid` to make local product ids.

## What the app does

- **Products:** add, search, view, edit and delete products.
- **Stock:** record deliveries, see restock history, and get warnings when stock
  is low.
- **Sales:** record a sale with stock checks, and keep the price charged at the
  time of sale.
- **Revenue:** see daily totals, item counts, average sale, and the sales list
  for any chosen day.

Data lives in memory. Closing the app clears changes and starts again from the
demo seed data in `lib/store/seed_data.dart`.

## Quick start

Requires the Flutter SDK with Dart `>=3.0.0 <4.0.0` (tested with Dart 3.13.2).

```bash
flutter pub get             # install dependencies
flutter run -d linux        # run the app (or -d chrome)
flutter test                # run unit and widget tests
flutter analyze             # static checks
dart run bin/demo.dart      # run the console demo: 8 numbered sections
```

## Screens

The app starts in `HomeShell`, which switches between three tabs: **Products**,
**Low stock**, and **Revenue**. The bottom bar also opens the add-product and
record-sale screens.

| Screen | File | Main job |
| --- | --- | --- |
| Product list | `lib/ui/product_list_screen.dart` | Today's summary, search, product tiles, low-stock badge |
| Product detail | `lib/ui/product_detail_screen.dart` | Price, stock, restock history, edit/delete/restock actions |
| Add product | `lib/ui/add_product_screen.dart` | Name, price and shelf capacity for a new product |
| Edit product | `lib/ui/edit_product_screen.dart` | Change name, price and low-stock percentage |
| Restock | `lib/ui/restock_screen.dart` | Quantity received, quick amounts, new-stock preview, capacity check |
| Record sale | `lib/ui/record_sale_screen.dart` | Product, quantity, sale date, stock check; empty state when no products exist |
| Low stock | `lib/ui/low_stock_screen.dart` | Products at or below their warning line, with a Restock button |
| Daily sales | `lib/ui/revenue_list_screen.dart` | Date picker, revenue summary, sales list for the chosen day |

## Project layout

```text
MarketStallManager/
├── bin/
│   └── demo.dart                      # Console demo of the whole flow
├── lib/
│   ├── main.dart                      # Entry point: seed data + HomeShell
│   ├── model/
│   │   ├── product.dart               # Product: id, name, price, stock, deliveries
│   │   ├── stock_item.dart            # Capacity, quantity, derived warn line
│   │   ├── restock.dart               # One delivery: date and quantity
│   │   └── sale_record.dart           # One sale: date, product, quantity, price
│   ├── service/
│   │   ├── inventory_service.dart     # Products, restocking, stock deduction
│   │   └── sales_service.dart         # Sales and revenue totals
│   ├── store/
│   │   └── seed_data.dart             # Demo products and sales
│   └── ui/
│       ├── home_shell.dart            # Products / Low stock / Revenue tabs
│       ├── *_screen.dart              # One file per screen
│       └── shared/                    # Reusable widgets (buttons, tiles, nav, etc.)
├── test/                              # Unit tests and widget/screen tests
├── docs/
│   ├── model.md                       # Every class explained in plain English
│   ├── flutter-architecture.md        # Layers, folders and service API
│   ├── milestone-3/                   # UI spec, wireframes and flow sheets
│   └── MILLESTONE-*.docx / *.pdf      # Submitted milestone reports
├── tools/                             # Scripts that generate the SVG wireframes
├── linux/ web/                        # Flutter platform folders
└── pubspec.yaml
```

## Using the services

```dart
import 'package:market_stall_manager/model/sale_record.dart';
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';

final inventory = InventoryService();
final sales = SalesService(inventory);
final day = DateTime(2026, 11, 16);

final product = inventory.addProduct(
  name: 'Coca-Cola Can', price: 1.50, shelfCapacity: 40,
);
inventory.restock(productId: product.id, quantity: 10, day: day);

final SaleRecord sale = sales.sell(
  productId: product.id, quantity: 3, day: day,
);
print(sale.totalInCents);            // 450
print(sales.dayTotalInCents(day));   // 450
```

`addProduct` makes the id itself, so the caller never supplies one. New products
start with zero stock.

## Business rules

- Names are trimmed, runs of spaces are collapsed, and names are compared
  without regard to case. Duplicate names are rejected.
- Price, capacity and quantities must be positive. Price must also be a finite
  number, and at least one cent after converting to cents.
- Money is passed in dollars (for example `1.50`) and stored as integer cents
  (`150`). A whole-number price like `2` means `$2.00`.
- The low-stock warn line is `ceil(capacity × lowStockPercentage / 100)`,
  default 30%, capped at `capacity - 1` so a full shelf is never low. A shelf of
  40 warns at 12 or fewer; a 1-item shelf warns only when empty. The percentage
  can be changed from 0 to 100 on the Edit Product screen; the threshold itself
  is calculated, never typed.
- A restock cannot take stock above the shelf capacity.
- A sale cannot take more than the stock on hand. The price and product name are
  copied into the sale, so later changes or a deletion do not rewrite history.
- Deleting a product leaves its past sales, and their revenue, in the till.
- `dayTotalInCents` counts sales on the same calendar day, whatever the time of
  day.
- Invalid operations throw an `Exception` with a readable message and change
  nothing.

## Tests

```bash
flutter test
flutter analyze
```

`test/` has 72 unit tests for the models and services, plus 17 Flutter tests for
the screens and navigation (89 tests in total). The tests cover normal cases,
edge cases and invalid operations.

## Documents and diagrams

`docs/model.md` explains each class, with a class diagram and a worked example.
`docs/flutter-architecture.md` describes the layers, folders and service API.

`docs/milestone-3/README.md` is the index for the UI specification: three user
flows, nine screen wireframes, three annotated flow sheets, a widget tree per
screen and a list of shared widgets. The SVGs are generated, not hand-drawn.
Node.js is only needed if you change a screen and want the diagrams regenerated:

```bash
node tools/wireframes.js       # docs/milestone-3/wireframes/*.svg
node tools/flow-diagrams.js    # docs/milestone-3/flows/*.svg
```
