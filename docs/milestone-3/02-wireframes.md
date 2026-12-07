# 1.2 Wireframes

Low-fidelity wireframes, one per screen used in the user flows. Basic shapes
only — rectangles, circles, lines and text. No colour, no images, no final
styling.

Each wireframe is labeled with the same screen name used in
[01-user-flows.md](01-user-flows.md).

| Screen | File | Story | Shown with |
|---|---|---|---|
| `ProductListScreen` | [product-list-screen.svg](wireframes/product-list-screen.svg) | US-1, US-2 | low-stock badges |
| `ProductDetailScreen` | [product-detail-screen.svg](wireframes/product-detail-screen.svg) | US-1, US-2 | restock history |
| `ProductFormScreen` | [product-form-screen.svg](wireframes/product-form-screen.svg) | US-1 | duplicate-name error |
| `DeleteProductDialog` | [delete-product-dialog.svg](wireframes/delete-product-dialog.svg) | US-1 | confirmation |
| `RestockScreen` | [restock-screen.svg](wireframes/restock-screen.svg) | US-2 | zero-quantity error |
| `LowStockScreen` | [low-stock-screen.svg](wireframes/low-stock-screen.svg) | US-2 | three items needing restock |
| `SellScreen` | [sell-screen.svg](wireframes/sell-screen.svg) | US-3 | oversell error |
| `DailySalesScreen` | [daily-sales-screen.svg](wireframes/daily-sales-screen.svg) | US-3 | a day with two sales |

## Screen notes

**`ProductListScreen`** — entry point and the only screen reachable from the
bottom navigation in three directions. Each `ProductTile` carries name, price
and quantity; a `LOW STOCK` badge appears when quantity ≤ threshold. Tapping a
tile opens the detail screen, tapping a badge's row goes to low stock.

**`ProductDetailScreen`** — one product: price with a change-price action,
stock with its minimum and a restock action, the delivery history from
`Product.restocks`, and the edit/delete actions.

**`ProductFormScreen`** — the same screen serves add and edit. ID is editable
only when adding (it is the key `findById` uses). The error banner sits above
the form and the offending field gets a bold outline plus a message underneath,
matching the two places an error can appear.

**`DeleteProductDialog`** — modal over the detail screen, so it appears on its
own sheet here. Cancel returns to detail; Delete removes the product and
returns to the list.

**`RestockScreen`** — quantity, optional quick amounts, delivery date and a
live preview of the resulting stock. Shows the zero-quantity error.

**`LowStockScreen`** — the result of `lowStockProducts()`, each row showing
quantity against the minimum with a small bar; every row has a direct restock
action.

**`SellScreen`** — product picker, quantity with stepper, sale date and a live
total of quantity × unit price. Shows the oversell error from `takeFromStock`.

**`DailySalesScreen`** — day picker, the total from `dayTotal`, three small
summary figures and the day's individual sales.

All screens are drawn at 360 × 640 logical pixels, a typical phone viewport.
