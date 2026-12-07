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

## User stories (from Milestone 1)

- **US-1** — As a stall owner, I want to manage products so that I can maintain
  accurate product information. Add, view, edit, delete; reject missing
  information, duplicate product IDs, negative prices.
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
| `ProductFormScreen` | US-1 (add, edit price) | `addProduct`, `changePrice` |
| `DeleteProductDialog` | US-1 (delete) | `deleteProduct` |
| `RestockScreen` | US-2 | `restock` |
| `LowStockScreen` | US-2 | `lowStockProducts()` |
| `SellScreen` | US-3 | `sell` → `takeFromStock` |
| `DailySalesScreen` | US-3 | `dayTotal`, `sales` |

## Business rules shown in the UI

Every error message in the wireframes comes from a precondition already
enforced by the services in `lib/service/`:

| Rule | Service |
|---|---|
| Product id / name must not be empty | `addProduct` |
| Product id must be unique | `addProduct` |
| Product name must be unique (case-insensitive) | `addProduct` |
| Price must be greater than zero | `addProduct`, `changePrice` |
| Low-stock threshold must not be negative | `addProduct` |
| Restock quantity must be greater than zero | `restock` |
| Sale quantity must be greater than zero | `sell` |
| Cannot sell more than the stock on hand | `takeFromStock` |
| Product must exist | `findById`, `indexOf` |

## Known gaps vs Milestone 2

Design-only items that the current services cannot do yet. They are specified
because Milestone 1 lists them in US-1's acceptance criteria.

- **Edit name / threshold** — only `changePrice` exists; US-1 says "edit
  products". Rename and threshold edits are shown in `ProductFormScreen` and
  need service support in M4.
- **Sales list** — `daily revenue` is the M1 wording; `DailySalesScreen` also
  lists the day's sales, which `SalesService.sales` already exposes.
- **Delete and past sales** — `deleteProduct` removes the product but leaves
  existing `Sale` records pointing at the deleted id, so `DailySalesScreen` can
  still show them. Keep that behaviour (revenue stays correct) unless products
  must be shown by name in old sales.
