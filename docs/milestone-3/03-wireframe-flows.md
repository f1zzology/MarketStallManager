# 1.3 User Flows with Wireframes

Each flow from [1.1](01-user-flows.md) with every screen box replaced by its
wireframe from [1.2](02-wireframes.md), so the story can be read screen by
screen. Arrows are labeled with the user action that triggers the navigation.
Error screens are included.

## US-1 — Manage products

![US-1 wireframe flow](flows/us-1-wireframe-flow.svg)

Read left to right, top to bottom:

1. **ProductListScreen** → *tap "Add product"* → **ProductFormScreen**
2. Invalid input returns to the same form with the message shown (self-loop on
   the right). The wireframe shows the duplicate-name case.
3. *tap "Save"* with valid input → **ProductDetailScreen** for the new product.
4. *tap "Edit"* → **ProductFormScreen** with fields prefilled (id locked).
   Invalid price loops back on the left.
5. *tap "Delete product"* → **DeleteProductDialog** → *tap "Delete"* →
   **END, product deleted**.

## US-2 — Track stock quantities

![US-2 wireframe flow](flows/us-2-wireframe-flow.svg)

1. **ProductListScreen** shows quantity and a low-stock badge per tile →
   *tap "Low stock"* → **LowStockScreen**.
2. *tap a product* → **ProductDetailScreen** with stock and delivery history.
3. *tap "Restock"* → **RestockScreen**. A zero quantity shows the error and
   loops back.
4. *tap "Confirm restock"* → **ProductDetailScreen (restocked)** → *tap "Back"*
   → **END, stock updated**.

## US-3 — Record sales and daily revenue

![US-3 wireframe flow](flows/us-3-wireframe-flow.svg)

1. **ProductListScreen** → *tap "Sell"* → **SellScreen**.
2. A zero or excessive quantity shows the error and loops back. The wireframe
   shows the oversell case (99 requested, 3 on hand).
3. *tap "Confirm sale"* → **SellScreen (confirmed)** with the total.
4. *tap "View sales"* → **DailySalesScreen** with the day total and the sale
   just recorded.
5. *tap "Sales"* from the list reaches the same screen directly.

## Error and alternative paths covered

| Story | Screen | Trigger | Handling |
|---|---|---|---|
| US-1 | `ProductFormScreen` | blank id/name, duplicate id, duplicate name, price ≤ 0, threshold < 0 | message shown, stays on form, nothing saved |
| US-1 | `DeleteProductDialog` | owner changes their mind | *tap "Cancel"* returns to detail, product kept |
| US-2 | `RestockScreen` | quantity ≤ 0 | message shown, stays on form, stock unchanged |
| US-3 | `SellScreen` | quantity ≤ 0 | message shown, stays on form |
| US-3 | `SellScreen` | quantity > stock on hand | "Not enough stock" message, stays on form, stock and revenue unchanged |
