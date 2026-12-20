# Flutter architecture

A plain-English map of how the app is wired, so both of us know where code
goes and what we may call.

## The big picture

```text
Screen  ──calls──▶  AppStore  ──calls──▶  Service  ──creates──▶  Model
```

- **Model** (`lib/model/`): plain data classes with no Flutter in them —
  `Product`, `StockItem`, `Restock`, `SaleRecord`. `formatCents` also lives here.
- **Service** (`lib/service/`): all business rules and validation, already
  tested. `InventoryService` owns products and stock; `SalesService` owns sales
  and revenue.
- **Store** (`lib/store/`): one `AppStore` object holds both services. Screens
  talk to the store only, never to the services directly. It is a plain class,
  just like `GroceryService` in the course repo.
- **Screens** (`lib/ui/`): Flutter widgets, one file per screen. They receive
  `store` through their constructor and hold product **ids** (`String`), not
  `Product` objects, because every change replaces the `Product` with a new
  object.
- **`lib/main.dart`** creates the store and starts the app with `MaterialApp`,
  like the course repo.

## Folders and owners

`[A]` = you, `[B]` = teammate. Do not edit the other person's files.

```text
lib/
├── main.dart                  entry point: MaterialApp + seedStore()                  [B]
├── model/                     data classes, formatCents — frozen                      [ask first]
├── service/                   rules and validation — frozen                          [ask first]
├── store/
│   ├── app_store.dart         AppStore — the only API screens use                    [A]
│   └── seed_data.dart         demo data until persistence lands                      [A]
└── ui/
    ├── product_list_screen.dart       done                                            [A]
    ├── product_detail_screen.dart     next                                            [A]
    ├── product_form_screen.dart       to add                                          [B]
    ├── delete_product_dialog.dart     to add                                          [B]
    ├── restock_screen.dart            to add                                          [B]
    ├── low_stock_screen.dart          to add                                          [B]
    ├── sell_screen.dart               to add                                          [B]
    └── daily_sales_screen.dart        to add                                          [B]
```

Keep one file per screen in `lib/ui/`. Put a shared widget in `lib/ui/` only
when a second screen needs it.

## AppStore API

### Read

| Call | Returns | Used by |
| --- | --- | --- |
| `products` | `List<Product>`, in the order added | ProductList, LowStock, Sell |
| `product(id)` | `Product?` for that id | Detail, Form, Restock |
| `lowStockIds` | ids of products at or below their warn line | LowStock |
| `sales` | `List<SaleRecord>`, unmodifiable, oldest first | DailySales |
| `dayTotalInCents(day)` | `int` cents sold on that calendar day | DailySales |
| `bestDay()` | `DateTime?` — the day with the most money, null if no sales | sales board (later) |
| `bestDayTotalInCents()` | `int` cents made on the best day, 0 if no sales | sales board (later) |

### Write

| Call | Plain English | Screen |
| --- | --- | --- |
| `addProduct(name:, capacity:, price:)` | new product, price in dollars | Form |
| `changePrice(productId:, newPrice:)` | change price only (name and capacity are locked) | Form |
| `deleteProduct(productId:)` | remove product | Delete dialog |
| `restock(productId:, quantity:, day:)` | add stock, record the delivery | Restock |
| `sell(productId:, quantity:, day:)` | take stock and record the sale in one step | Sell |

### Rules that come with the API

- **Money:** writes take dollars as `double` (e.g. `1.50`); reads give cents as
  `int` (`priceInCents`, `totalInCents`, `dayTotalInCents`). Show money with
  `'\$${formatCents(cents)}'`.
- **Errors:** invalid input throws an `Exception` with a readable message
  (duplicate name, price below one cent, restocking past capacity, selling more
  than stock). Nothing changes when it throws. Screens wrap the call in
  `try`/`catch` and show the message, e.g. in a `SnackBar`.
- **Low stock:** the warn line is derived from each product's capacity —
  `product.stock.lowStockThreshold` and `product.stock.isLowStock`. Percentage
  is 30% by default and is not typed by the owner.
- **Sales survive deletion:** `SaleRecord` copied the name and price at sale
  time, so history is not rewritten when a product changes or is deleted.

## Dart words you will see

| Word | Plain English |
| --- | --- |
| `class` | A blueprint for an object. `AppStore` is the blueprint for our store. |
| `final` | Set once, never changed after that. |
| `late final` | Filled in later, the first time it is used. |
| `Product?` | A `Product` that might be missing (`null`). |
| `product!` | "I know this is not null." Only use it when you checked already. |
| `required` | The caller must write this named argument. |
| `List<String>` | A list of text values (here: product ids). |
| `StatelessWidget` | A screen that only shows things. It has no changing fields. |
| `StatefulWidget` | A screen that can change while it is open (it has a `State` class). |
| `widget.store` | Inside the state class, `widget` is the screen object; `widget.store` reaches its `store`. |
| `setState(() { ... })` | "I changed something, redraw this screen." |
| `try / catch` | Run code that might fail (a service throws an `Exception`), then show the message instead of crashing. |

## How a screen works

A screen that only shows data is a `StatelessWidget` with a short `build`:

```dart
class SomeScreen extends StatelessWidget {
  const SomeScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = store.products;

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

- Keep a small screen in one file. Split a widget into its own file only when a
  second screen needs it.
- A screen with buttons or text fields is a `StatefulWidget` with `setState`,
  like `GroceryScreen` and `GroceryForm` in the course repo.
- Event handlers are named `onXxx`, like `onCreate` and `onCancel`.
- Wrap store writes in `try`/`catch` and show the error message in a `SnackBar`.
- The home screen loops over `store.products` with a `Column` and a `for`
  loop. Other screens can use `store.product(id)` for one product.

## Tests

- `test/app_store_test.dart` — unit tests for the store.
- `test/widget_test.dart` — widget tests; pump `MaterialApp(home: ProductListScreen(store: store))`
  or your own `AppStore()`.
- `flutter test` runs everything; `flutter analyze` checks lints.

## Order of work

1. Teammate: `ProductFormScreen`. You: add the button that opens it from
   `ProductListScreen`. Result: add a product and see it in the list.
2. You: `ProductDetailScreen`.
3. Teammate: `RestockScreen`, `LowStockScreen`.
4. Teammate: `SellScreen`, `DailySalesScreen`.
5. You: persistence in `AppStore` once the screens work in memory.