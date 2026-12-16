# Milestone 3 — UI Specification

UI specification for **Market Stall Manager**, built from the model and services
delivered in Milestone 2. User stories (US-1…US-3) are taken verbatim from the
Milestone 1 report.

## Documents

| File | Covers |
|---|---|
| [01-user-flows.md](01-user-flows.md) | §1.1 — one flow chart per user story, with error paths |
| [02-wireframes.md](02-wireframes.md) | §1.2 — one wireframe per screen |
| [03-wireframe-flows.md](03-wireframe-flows.md) | §1.3 — flows with wireframes and labeled actions |
| [04-screen-decomposition.md](04-screen-decomposition.md) | §2.1 — widget tree per screen |
| [05-reusable-widgets.md](05-reusable-widgets.md) | §2.2 — shared widgets, screens, parameters |

Diagrams: §1.1 is written in Mermaid (rendered by GitHub, GitLab and VS Code);
§1.2 and §1.3 are plain SVG images that open in any viewer and import into Word
(`wireframes/*.svg`, `flows/us-*-wireframe-flow.svg`).

The SVGs are generated, not hand-drawn:

```text
node tools/wireframes.js       # all 9 wireframes
node tools/flow-diagrams.js    # the 3 flow sheets, reusing those wireframes
```

## User stories (from Milestone 1)

- **US-1** — As a stall owner, I want to manage products so that I can maintain
  accurate product information. Add, view, edit, delete; reject missing
  information, duplicate products, negative prices.
- **US-2** — As a stall owner, I want to track stock quantities so that I know
  when products need restocking. View quantities, record additional stock;
  reject zero/negative restock; warn at or below the minimum level.
- **US-3** — As a stall owner, I want to record sales so that stock and daily
  revenue are updated accurately. Total = quantity × price; reject zero,
  negative or excessive quantities; success reduces stock and raises revenue;
  failure changes neither.

## Screens

Each screen is one top-level widget named `…Screen` (or `…Dialog` for modal
screens). The same name is used in flows, wireframes and widget trees.

| Screen | Story | Backed by |
|---|---|---|
| `ProductListScreen` | US-1, US-2 | `InventoryService.products`, `lowStockProducts()` |
| `ProductDetailScreen` | US-1, US-2 | `Product.stock`, `Product.restocks` |
| `ProductFormScreen` | US-1 (add; edit price) | `addProduct`, `changePrice` |
| `DeleteProductDialog` | US-1 (delete) | `deleteProduct` |
| `RestockScreen` | US-2 | `restock` |
| `LowStockScreen` | US-2 | `lowStockProducts()` |
| `SellScreen` | US-3 | `sell` → `takeFromStock` |
| `DailySalesScreen` | US-3 | `dayTotalInCents`, `sales` |

## How the UI follows the model

The wireframes show what the services actually accept, not what an older draft
of the design said. Three decisions matter most:

**The owner never types an id.** `addProduct` generates a UUID. A typed id is
a key the owner can duplicate or mistype, and `findById` would then return the
wrong product. The form has no id field, and rows show the name.

**The owner types capacity, not a threshold.** `StockItem` derives the warning
line as `ceil(capacity × lowStockPercentage / 100)`, 30% by default, capped at
`capacity - 1` so a full shelf is never low. So a 40-item shelf warns at 12, a
24-item shelf warns at 8, and a 1-item shelf warns only when empty. There is one
number to maintain instead of two that can disagree, and the form previews the
consequence rather than asking for it.

**Stock is shown against capacity, never as a bare count.** `8 of 40 · 20%`
with a bar tells the owner something `8` does not. That is also why
`isLowStock` is a derived property and not a stored flag.

## Business rules shown in the UI

Every error message in the wireframes comes from a precondition already
enforced by the services in `lib/service/`:

| Rule | Service |
|---|---|
| Product name must not be empty | `addProduct` |
| Product name must be unique (case-insensitive) | `addProduct` |
| Price must be greater than zero | `addProduct`, `changePrice` |
| Shelf capacity must be greater than zero | `addProduct` |
| Low-stock percentage must be between 0 and 100 | `addProduct` |
| Restock quantity must be greater than zero | `restock` |
| Restocking must not exceed shelf capacity | `restock` |
| Sale quantity must be greater than zero | `sell` |
| Cannot sell more than the stock on hand | `takeFromStock` |
| Product must exist | `findById`, `indexOf` |

## Known gaps vs Milestone 2

Design-only items that the current services cannot do yet. They are specified
because Milestone 1 lists them in US-1's acceptance criteria.

- **Edit name or capacity** — only `changePrice` exists; US-1 says "edit
  products". The edit wireframe therefore shows name and capacity locked and
  only the price editable. Rename and capacity edits need service support.
- **Change capacity after creation** — `StockItem` has no `withCapacity`, so a
  shelf size is fixed once the product exists. Adding it would move every
  warn line with it, which is the point of deriving the line from capacity.
- **Delete and past sales** — `deleteProduct` removes the product but leaves
  existing `SaleRecord`s pointing at the deleted id, so `DailySalesScreen` can
  still show them and revenue stays correct. The dialog states this.
- **Persistence** — nothing is written to disk; the catalogue lasts as long as
  the process. Local storage is Milestone 4 and changes no screen on this list.
