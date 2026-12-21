# 1.3 User Flows with Wireframes

Each flow from [1.1](01-user-flows.md) with every screen box replaced by its
wireframe from [1.2](02-wireframes.md), so the story can be read screen by
screen. Arrows are labeled with the user action that triggers the navigation.
Each step lists the rules the service checks and, where relevant, the error
path.

The screens in these sheets are the same files as the wireframes — they are
generated from one source, so a flow can never show an outdated screen.

## US-1 — Manage products

![US-1 wireframe flow](flows/us-1-wireframe-flow.svg)

1. **ProductListScreen** → *tap "Add product"* → **ProductFormScreen**.
2. Type name, price and shelf capacity. No id and no threshold: the service
   generates the first and derives the second. Invalid input stays on the form
   with a message above it; the sheet shows the duplicate-name case.
3. *tap "Save"* with valid input → the product is saved and its
   **ProductDetailScreen** opens.
4. *tap "Edit product"* → **ProductFormScreen** again, name and capacity
   locked, price editable. A non-positive price loops back with an error.
5. *tap "Delete product"* → **DeleteProductDialog** → *tap "Delete"* →
   **END**, product deleted and past sales kept.

## US-2 — Track stock quantities

![US-2 wireframe flow](flows/us-2-wireframe-flow.svg)

1. **ProductListScreen** shows `8 of 40 · 20%` and a low-stock badge per tile →
   *tap "Low stock"* → **LowStockScreen**.
2. **LowStockScreen** lists exactly `lowStockProducts()`, each row showing how
   far below the warn line it is → *tap a row* → **ProductDetailScreen**.
3. **ProductDetailScreen** shows stock against capacity, the warn line and the
   delivery history → *tap "Restock"* → **RestockScreen**.
4. Type a quantity: zero or negative shows one error, a delivery that would
   exceed capacity shows another. The preview line shows
   `new stock = 8 + 40 = 48 (over 40)` and the maximum this delivery can be.
5. *tap "Confirm restock"* with a valid quantity → **END**, stock raised and
   the delivery added to history.

## US-3 — Record sales and daily revenue

![US-3 wireframe flow](flows/us-3-wireframe-flow.svg)

1. **ProductListScreen** → *tap "Sell"* → **SellScreen**.
2. **SellScreen** shows the stock hint (`8 on shelf · $1.50 each`) and a live
   total. A zero quantity or an oversell shows an error and stays on the form;
   the sheet shows `99 requested, 8 on hand`.
3. *tap "Confirm sale"* → the sale is recorded, stock drops, and
   **DailySalesScreen** shows the new total. The price was captured at the
   moment of sale, so a later price change cannot alter it.
4. *tap "Revenue"* in the bottom bar reaches the same screen for any other day.

## Error and alternative paths covered

| Story | Screen | Trigger | Handling |
|---|---|---|---|
| US-1 | `ProductFormScreen` (add) | blank name, duplicate name, price ≤ 0, capacity ≤ 0 | message shown, stays on form, nothing saved |
| US-1 | `ProductFormScreen` (edit) | price ≤ 0 | message shown, stays on form, price unchanged |
| US-1 | `DeleteProductDialog` | owner changes their mind | *tap "Cancel"* returns to detail, product kept |
| US-2 | `RestockScreen` | quantity ≤ 0 | message shown, stays on form, stock unchanged |
| US-2 | `RestockScreen` | stock + quantity > capacity | "Restocking would exceed shelf capacity", stays on form |
| US-3 | `SellScreen` | quantity ≤ 0 | message shown, stays on form |
| US-3 | `SellScreen` | quantity > stock on hand | "Not enough stock" message, stays on form, stock and revenue unchanged |

## What the design deliberately does not offer

| Missing action | Why |
|---|---|
| Typing a product id | It is a UUID; `addProduct` generates it so it is unique |
| Typing a low-stock threshold | Derived from capacity, so the two can never disagree |
| Editing name or capacity | `changePrice` is the only edit in this milestone; fields are shown locked |
| Restocking over capacity | A hard rule in `restock`, so the shelf never reports more than it holds |
| Selling with no stock left | A hard rule in `takeFromStock`; the sale is never recorded |
