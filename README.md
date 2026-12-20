# Market Stall Manager

A small offline tool for a market stall, written in Dart. It keeps a product
catalogue, stock levels, delivery history and daily sales in memory. Nothing
uses the network: the only package is `uuid`, which makes product ids locally.

The repository has four parts:

| Part                    | Where                    | State                                    |
| ----------------------- | ------------------------ | ---------------------------------------- |
| Dart model and services | `lib/model/`, `lib/service/`, `test/` | Working code, 50 unit tests  |
| Flutter app             | `lib/main.dart`, `lib/ui/`, `lib/store/` | First screen working, 4 store tests + 1 widget test |
| UI specification        | `docs/milestone-3/`      | Markdown and SVG only — no Flutter code  |
| Clickable demo          | `demo/index.html`        | Standalone HTML, opens without a server   |

## Quick start

Requires Dart `>=3.0.0 <4.0.0` (tested with Dart 3.13.2).

```bash
dart pub get          # install dependencies
dart run bin/demo.dart # run the console demo: 8 numbered sections
flutter test          # run the tests
flutter analyze       # static checks
flutter run -d linux  # run the app (or -d chrome)
```

## Project layout

```text
MarketStallManager/
├── bin/
│   └── demo.dart                     # Console demo of the whole flow
├── lib/
│   ├── main.dart                     # Entry point: store + MaterialApp
│   ├── model/
│   │   ├── product.dart             # Product: id, name, price, stock, deliveries
│   │   ├── stock_item.dart          # Capacity, quantity, derived warn line
│   │   ├── restock.dart             # One delivery: date and quantity
│   │   └── sale_record.dart         # One sale: date, product, quantity, price
│   ├── service/
│   │   ├── inventory_service.dart   # Products, restocking, stock deduction
│   │   └── sales_service.dart       # Sales and daily revenue
│   ├── store/
│   │   ├── app_store.dart           # AppStore: the only API screens use
│   │   └── seed_data.dart           # Demo seed data until persistence lands
│   └── ui/
│       └── product_list_screen.dart # First screen (product list)
├── test/                             # 50 unit + 4 store + 1 widget test
├── docs/
│   ├── model.md                      # Every class explained in plain English
│   ├── flutter-architecture.md       # Layers, folders, owners, AppStore API
│   ├── milestone-3/                  # UI spec, wireframes and flow sheets
│   └── MILLESTONE-*.docx / *.pdf      # Submitted milestone reports
├── demo/index.html                   # Offline browser demo
├── tools/                            # Scripts that generate the SVGs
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
print(sale.totalInCents);     // 450
print(sales.dayTotalInCents(day));   // 450
```

`addProduct` makes the id itself, so the caller never supplies one. New products
start with zero stock.

## Business rules

- Names are trimmed, have runs of spaces collapsed, and are compared without
  regard to case. Duplicates are rejected.
- Price, capacity and quantities must be positive. Price must also be a finite
  number — `NaN` and `Infinity` are rejected.
- The low-stock warn line is `ceil(capacity × lowStockPercentage / 100)`,
  default 30%, capped at `capacity - 1` so a full shelf is never low. A shelf of
  40 warns at 12 or fewer; a 1-item shelf warns only when empty. It is
  calculated, never typed.
- A restock cannot take stock above the shelf capacity.
- A sale cannot take more than the stock on hand. The price and product name are
  copied into the sale, so later changes or a deletion do not rewrite history.
- Deleting a product leaves its past sales, and their revenue, in the till.
- `dayTotalInCents` counts sales on the same calendar day, whatever the time of day.

## Documents and diagrams

`docs/model.md` explains each class, with a class diagram and a worked example.

`docs/milestone-3/README.md` is the index for the UI specification: three user
flows, nine screen wireframes, three annotated flow sheets, a widget tree per
screen and a list of shared widgets. The SVGs are generated, not hand-drawn.
Node.js is only needed if you change a screen and want the diagrams regenerated:

```bash
node tools/wireframes.js       # docs/milestone-3/wireframes/*.svg
node tools/flow-diagrams.js    # docs/milestone-3/flows/*.svg
```
