# The Model, Class by Class

This page explains **what every class in `lib/model/` and `lib/service/` is for**, in plain
English, with no Dart knowledge assumed. If a reviewer only reads one file, it should be this
one.

---

## 1. The stall in one picture

A market stall sells a fixed list of products (Coca-Cola, chips, water). For each product the
owner needs to know:

1. **What it is** — name, price.
2. **How much is on the shelf** — and when to buy more.
3. **What came in** — each delivery.
4. **What went out** — each sale.

That list of four questions is the whole model. Each class below answers exactly one of them.

---

## 2. Two kinds of class

The code is split into two folders, and the difference matters:

| Folder | Classes | Job | Analogy |
|--------|---------|-----|---------|
| `lib/model/` | `Product`, `StockItem`, `Restock`, `SaleRecord` | **Hold data.** They store facts and answer simple questions about themselves. They never decide anything and never touch other objects. | A paper form that has already been filled in. |
| `lib/service/` | `InventoryService`, `SalesService` | **Enforce the rules.** They keep the list of products and sales, check the input, and decide whether an action is allowed. | The stall owner reading and stamping the forms. |

Rule of thumb: a **model** can only answer "what am I?", a **service** decides "are you allowed
to do that?".

This is why `Product` has no `addProduct()` method and `InventoryService` has no `price` field.
Mixing the two is what makes small projects unreadable.

---

## 3. `Product` — one item the stall sells

> "A Coca-Cola can costs $1.50, we have 8 on the shelf out of 40, and these are the deliveries
> we received."

**Holds:**

| Field | Type | Meaning |
|-------|------|---------|
| `id` | `String` | Unique code (a generated UUID). Two different products may share a name in real life, but never share an id. |
| `name` | `String` | What the customer asks for. |
| `priceInCents` | `int` | Current selling price in whole cents ($1.50 is stored as 150). |
| `stock` | `StockItem` | The quantity question — see §4. |
| `restocks` | `List<Restock>` | Every delivery ever received — see §5. |

**Methods:** `withPrice()`, `withStock()`, `withRestock()`.

These three do **not** modify the product. They return a *new* `Product` with one field changed.
That is what "immutable" means, and it is a deliberate choice:

- Nothing else in the program can accidentally change a price behind your back.
- `InventoryService` stays in control: it builds the new object and puts it back in the list.

**Why is it one class and not four?** Because these five fields only make sense together. A
price with no product, or stock with no product, is meaningless.

---

## 4. `StockItem` — how much is on the shelf, and when to worry

> "The shelf holds 40. There are 8 left. That is below 30% of the shelf, so warn me."

**Holds:**

| Field | Type | Meaning |
|-------|------|---------|
| `capacity` | `int` | How many fit on the shelf. This is the **reference point**, not a hard limit. |
| `quantity` | `int` | How many are there right now. |
| `lowStockPercentage` | `int` | The warning line, as a percentage of capacity. Default 30. |

**Calculated, not stored:**

```dart
int lowStockThreshold {
  final int percentageLine = (_capacity * _lowStockPercentage / 100).ceil();
  return percentageLine < _capacity ? percentageLine : _capacity - 1;
}
bool get isLowStock => _quantity <= lowStockThreshold;
```

For a 40-can shelf at 30%, the threshold is 12, so `isLowStock` becomes true at 12 cans or
fewer. Because the threshold is **derived** from capacity, changing the shelf size
automatically moves the warning line — nobody has to update a second number by hand.

`ceil()` rounds up, so a small shelf (5 items at 30% = 1.5) warns at 2 rather than 1. Warning
one item early costs nothing; warning one item late means an empty shelf.

The line is capped at `capacity - 1`, because a **full** shelf must never count as low. Without
the cap, a 1-item shelf at 30% gets `ceil(0.3) = 1`, so 1 of 1 is low and the restock that would
clear it is refused — the product sits on the low-stock list forever. The cap also covers a 40-item
shelf at 100%. A 1-item shelf therefore warns only when empty (`threshold = 0`).

**Why is this a separate class from `Product`?** Because "how much is on the shelf" is a rule
of its own, and the low-stock maths deserves to be tested on its own (it is — see
`test/inventory_service_test.dart`). Keeping it separate also means `Product` does not have to
grow a `capacity`, `quantity`, `percentage` and `threshold` field of its own.

---

## 5. `Restock` — one delivery, written down

> "On 16 November, 24 cans arrived."

**Holds:** `day` (when) and `quantity` (how many). Nothing else, deliberately.

A restock is a **receipt**. It records history; it does not change anything by itself. The
stock change happens in `InventoryService.restock()`, which adds a `Restock` record *and*
updates the quantity together, so the two cannot drift apart.

**Why not just store a number?** Because "we have 30 cans" does not tell the owner whether that
is one delivery or five. The delivery list answers "when did I last order, and how much?" —
which is the question the owner actually asks.

---

## 6. `SaleRecord` — one sale, written down

> "On 16 November, 3 cans were sold at $1.50 each."

**Holds:** `day`, `productId`, `productName`, `quantity`, `unitPriceInCents`.

`totalInCents` is a shortcut: `quantity × unitPriceInCents`.

**Two details that look odd but are on purpose:**

1. **It stores `productId` and `productName`, not a `Product`.** If it held the product itself,
   deleting a product would delete its sales history too — and the day's revenue would silently drop.
   An id is just a label, so the sale survives. The name is copied at sale time for the same reason
   the price is: after a delete, the id no longer resolves to anything, and the receipt still has to
   say what was sold.
2. **It stores `unitPriceInCents` at the moment of sale.** If the owner raises the price tomorrow,
   yesterday's revenue must not change. This is why `SalesService.sell()` copies
   `product.priceInCents` *before* deducting stock.

---

## 7. `InventoryService` — the shelf keeper

> "This is the list of everything we sell. Nobody changes it except through me."

**Holds:** `List<Product> products` — the whole catalogue.

**What it does:**

| Method | Decision it makes |
|--------|-------------------|
| `addProduct()` | Rejects empty names, non-positive prices, non-positive capacity, a percentage outside 0–100, and duplicate names. Generates the id. |
| `changePrice()` | Rejects a non-positive price. Returns a new product; old sales keep their old price. |
| `restock()` | Rejects zero/negative quantities and any delivery that would push stock **above shelf capacity**. |
| `takeFromStock()` | Rejects selling more than is on hand (no negative stock). |
| `deleteProduct()` | Removes the product and returns it. SaleRecords are **not** touched. |
| `lowStockProducts()` | The shopping list: every product where `isLowStock` is true. |
| `findById()` / `findByName()` / `indexOf()` | Lookups. `indexOf` throws when the id does not exist, so every caller gets the same error message. |

**Why does this class own the validations and not the models?** Because a model does not know
what else exists. Only the service can answer "is this name already taken?" — that requires the
full list.

---

## 8. `SalesService` — the till

> "Ring up a sale, and tell me what today made."

**Holds:** `List<SaleRecord> sales`, and a reference to the `InventoryService`.

**What it does:**

| Method | Decision it makes |
|--------|-------------------|
| `sell()` | Rejects zero/negative quantities and unknown products. Reads the price **first**, then asks the inventory to deduct stock, then stores the sale. If stock is short, `takeFromStock` throws and **no sale is recorded** — the two stay consistent. |
| `dayTotalInCents()` | Sums `totalInCents` for every sale on the same calendar day. |
| `isSameDay()` | Compares year, month and day only — 09:00 and 17:00 are the same selling day. |

**Why is this a separate service from `InventoryService`?** Two different jobs: the inventory
knows *what is in stock*, the till knows *what was sold*. `SalesService` needs the inventory to
deduct stock, so it holds a reference to it — one-way, never the reverse. That keeps the
dependency readable.

---

## 9. One story, every class

Follow a single Coca-Cola can through the whole system.

```
1. addProduct(name: "Coca-Cola Can", price: 1.50, shelfCapacity: 40)
       -> InventoryService checks the input, makes a UUID,
          creates StockItem(capacity: 40, quantity: 0, percentage: 30)
          and Product(id: "a3f…", name: "Coca-Cola Can", price: 1.50, stock: …)
       -> threshold = ceil(40 * 30 / 100) = 12

2. restock(productId: "a3f…", quantity: 10, day: 2026-11-16)
       -> InventoryService checks 0 + 10 <= 40        (allowed)
       -> Product.withStock(quantity: 10)  and  Product.withRestock(Restock(2026-11-16, 10))
       -> the product in the list is replaced by this new copy

3. lowStockProducts()
       -> 10 <= 12, so isLowStock is true
       -> the Coca-Cola can appears on the shopping list, even though stock went UP

4. sales.sell(productId: "a3f…", quantity: 3, day: 2026-11-16)
       -> SalesService reads priceInCents = 150 and name = "Coca-Cola Can"  (snapshots)
       -> InventoryService.takeFromStock(3)  -> quantity 7
       -> SaleRecord(2026-11-16, "a3f…", "Coca-Cola Can", 3, 150)

5. sales.dayTotalInCents(2026-11-16)
       -> 3 * 150 = 450

6. changePrice(newPrice: 1.75)
       -> a new Product with price 175 cents; the SaleRecord from step 4 still says 150
       -> dayTotalInCents for 16 Nov is still 450
```

Step 3 is the one worth saying out loud in a review: the can was *restocked* and is *still*
low, because 10 is below the 12 warning line. That is the threshold doing its job.

---

## 10. Class diagram

```mermaid
classDiagram
    class InventoryService {
        -List~Product~ products
        +addProduct(name, price, shelfCapacity, lowStockPercentage) Product
        +changePrice(productId, newPrice) Product
        +restock(productId, quantity, day) Restock
        +takeFromStock(productId, quantity) Product
        +deleteProduct(productId) Product
        +lowStockProducts() List~Product~
        +findById(productId) Product
        +findByName(name) Product
    }

    class SalesService {
        -InventoryService inventory
        -List~SaleRecord~ sales
        +sell(productId, quantity, day) SaleRecord
        +dayTotalInCents(day) int
        +isSameDay(a, b) bool
    }

    class Product {
        +String id
        +String name
        +int priceInCents
        +StockItem stock
        +List~Restock~ restocks
        +withPrice(newPrice) Product
        +withStock(newStock) Product
        +withRestock(newRestock) Product
    }

    class StockItem {
        +int capacity
        +int quantity
        +int lowStockPercentage
        +int lowStockThreshold
        +bool isLowStock
        +withQuantity(newQuantity) StockItem
    }

    class Restock {
        +DateTime day
        +int quantity
    }

    class SaleRecord {
        +DateTime day
        +String productId
        +String productName
        +int quantity
        +int unitPriceInCents
        +int totalInCents
    }

    InventoryService "1" o-- "0..*" Product : keeps
    SalesService "1" o-- "0..*" SaleRecord : keeps
    SalesService --> InventoryService : uses to deduct stock
    Product *-- "1" StockItem : owns
    Product *-- "0..*" Restock : history of
```

Read it as: boxes are classes, `+` is public, `-` is private, the arrows say *who contains whom*.
`SalesService` points at `InventoryService` with no arrow back — the dependency only goes one
way.

---

## 11. Questions a reviewer will ask

**Why is every field written `_id` with a `get id` below it?**
`_id` is private: nothing outside the class can assign it. The `get` line is the read-only
window. So `product.price` works, `product.price = 2` does not compile. Prices change through
`changePrice()` only, which is where the validation lives.

**Why return a new object instead of changing the old one?**
Because changing shared objects is how one screen quietly breaks another. Copy-on-write costs
one extra line per change and removes a whole class of bugs.

**Why does `Product` hold `Restock`s but `SaleRecord`s live in the till?**
Restocks belong to one product and are never shared. SaleRecords are queried across *all* products
("what did the stall make today?"), so they live in one list in `SalesService`.

**What stops stock going negative or above the shelf?**
`takeFromStock()` and `restock()` in `InventoryService`, and nowhere else. Every caller goes
through them.

**Where is the data saved to disk?**
Nowhere yet — everything lives in memory for this milestone. Persistence (a local JSON file) is
Milestone 4 and does not change any class on this page.

---

## 12. Where to find it

| Class | File |
|-------|------|
| `Product` | `lib/model/product.dart` |
| `StockItem` | `lib/model/stock_item.dart` |
| `Restock` | `lib/model/restock.dart` |
| `SaleRecord` | `lib/model/sale_record.dart` |
| `InventoryService` | `lib/service/inventory_service.dart` |
| `SalesService` | `lib/service/sales_service.dart` |
