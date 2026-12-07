# Market Stall Manager

Offline inventory and daily-sales manager for a small market stall, written in Dart.

## Features

- **Product & Stock Management**: Add products with unique IDs/names, update prices, delete products, restock inventory with delivery history, and detect low-stock items.
- **Sales Tracking**: Record sales, automatically deduct stock, preserve the unit price at the time of sale, and calculate daily revenue totals.
- **Validation**: Rejects invalid inputs (empty names/IDs, non-positive prices or quantities, duplicate products, and overselling).

## Project Structure

```text
MarketStallManager/
├── lib/
│   ├── main.dart                    # Demo CLI script exercising inventory & sales flows
│   ├── model/
│   │   ├── product.dart             # Product entity (id, name, price, stock, restocks)
│   │   ├── restock.dart             # Restock delivery record (day, quantity)
│   │   ├── sale.dart                # Sale record (day, productId, quantity, unitPrice)
│   │   └── stock_item.dart          # Stock quantity, capacity, and low-stock threshold
│   └── service/
│       ├── inventory_service.dart   # Product CRUD, restocking, stock deduction, low-stock queries
│       └── sales_service.dart       # Recording sales and computing daily totals
├── docs/
│   └── model.md                     # Plain-English explanation of every class
├── test/
│   ├── inventory_service_test.dart
│   └── sales_service_test.dart
├── pubspec.yaml
└── README.md
```

## Getting Started

### Prerequisites

- Dart SDK `>=3.0.0 <4.0.0`

### Install Dependencies

```bash
dart pub get
```

### Run the Demo

The demo lives in `lib/main.dart` (it imports the package, so it must stay under `lib/`):

```bash
dart run lib/main.dart
```

### Run Tests

```bash
dart test
```

## Usage

```dart
import 'package:market_stall_manager/service/inventory_service.dart';
import 'package:market_stall_manager/service/sales_service.dart';

final inventory = InventoryService();
final sales = SalesService(inventory);

final product = inventory.addProduct(name: 'Coca-Cola Can', price: 1.50, shelfCapacity: 40);
inventory.restock(productId: product.id, quantity: 10, day: DateTime(2026, 11, 16));

final sale = sales.sell(productId: product.id, quantity: 3, day: DateTime(2026, 11, 16));
print(sales.dayTotal(DateTime(2026, 11, 16))); // 4.50
```

New products start with zero stock. Their low-stock threshold is calculated as
30% of shelf capacity by default, rounded up to the next whole item. Pass
`lowStockPercentage` to `addProduct` to use a different percentage. Restocking
cannot increase stock beyond the shelf capacity.
