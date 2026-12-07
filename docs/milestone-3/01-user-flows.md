# 1.1 User Flows

One flow chart per user story from Milestone 1. Each flow has a start, the
screens, the user actions, the decisions taken by the application, an error or
alternative path, and an end. Decision diamonds are labeled with the condition
the app checks; the error branches reuse the exact preconditions enforced in
`lib/service/`.

Screen names in the flow match the wireframe names in
[02-wireframes.md](02-wireframes.md) exactly.

The charts are written in Mermaid, which GitHub, GitLab and VS Code render
directly. To export a picture, paste a block into
[mermaid.live](https://mermaid.live) or run `mmdc -i flow.mmd -o flow.png`.

---

## US-1 — Manage products

> As a stall owner, I want to manage products so that I can maintain accurate
> product information.

Covers add, view, edit and delete. Error paths: invalid or duplicate input on
add, and a non-positive price on edit.

```mermaid
%%{init: {"flowchart": {"curve": "stepBefore", "nodeSpacing": 70, "rankSpacing": 95}}}%%
flowchart TB
    START(["START"]) --> LIST["ProductListScreen<br/>lists every product<br/>with price and stock"]

    LIST -->|tap Add product| FORM["ProductFormScreen<br/>blank form"]

    FORM -->|tap Save| VALID{"Input valid?<br/>id + name filled,<br/>id + name unused,<br/>price above 0"}
    VALID -->|no| FORMERR["ProductFormScreen<br/>error message shown<br/>e.g. duplicate name"]
    FORMERR -->|fix and retry| FORM
    VALID -->|yes| SAVED(["END (add)<br/>product saved,<br/>back to list"])

    LIST -->|tap a product| DETAIL["ProductDetailScreen"]

    DETAIL -->|tap Edit| EDIT["ProductFormScreen<br/>fields prefilled"]
    EDIT -->|tap Save| PRICE{"Price<br/>above 0?"}
    PRICE -->|no| EDITERR["ProductFormScreen<br/>Product price must be<br/>greater than zero"]
    EDITERR -->|fix and retry| EDIT
    PRICE -->|yes| UPDATED(["END (edit)<br/>product updated,<br/>back to detail"])

    DETAIL -->|tap Delete product| DIALOG["DeleteProductDialog<br/>confirm or cancel"]
    DIALOG -->|tap Cancel| DETAIL
    DIALOG -->|tap Delete| DELETED(["END (delete)<br/>product removed,<br/>back to list"])
```

**Decisions the app makes**

| Decision | Rejected when | Message shown |
|---|---|---|
| `Input valid?` | id or name blank | "Product id/name must not be empty" |
| `Input valid?` | id already used | "Product with id \"P1\" already exists" |
| `Input valid?` | name already used, any case | "A product named \"Coca-Cola Can\" already exists" |
| `Input valid?` | price ≤ 0 | "Product price must be greater than zero" |
| `Input valid?` | threshold < 0 | "Low-stock threshold must not be negative" |
| `Price above 0?` | edited price ≤ 0 | "Product price must be greater than zero" |

---

## US-2 — Track stock quantities

> As a stall owner, I want to track stock quantities so that I know when
> products need restocking.

Covers viewing quantities, the low-stock warning, and recording a delivery.
Error path: zero or negative restock quantity.

```mermaid
%%{init: {"flowchart": {"curve": "stepBefore", "nodeSpacing": 70, "rankSpacing": 95}}}%%
flowchart TB
    START(["START"]) --> LIST["ProductListScreen<br/>quantity and low-stock<br/>badge on every tile"]

    LIST -->|tap Low stock| LOW["LowStockScreen<br/>products at or below<br/>their minimum"]
    LIST -->|tap a product| DETAIL["ProductDetailScreen<br/>stock and delivery<br/>history"]

    LOW -->|tap a product| DETAIL

    DETAIL -->|tap Restock| RESTOCK["RestockScreen<br/>quantity and date"]

    RESTOCK -->|tap Confirm restock| VALID{"Quantity<br/>above 0?"}
    VALID -->|no| ERR["RestockScreen<br/>Restock quantity must be<br/>greater than zero"]
    ERR -->|fix and retry| RESTOCK
    VALID -->|yes| DONE(["END<br/>stock increased,<br/>delivery added to history"])

    LIST -->|tap Back| END2(["END<br/>no change"])
```

**Acceptance criteria mapping**

| Criterion | Where it happens |
|---|---|
| View stock quantities | quantity shown on every `ProductTile` and on `ProductDetailScreen` |
| Record additional stock | `RestockScreen` → `InventoryService.restock` |
| Rejects zero/negative restock | the `Quantity above 0?` decision |
| Warning at or below minimum | `StockItem.isLowStock` (quantity ≤ threshold) drives the badge and `LowStockScreen` |

---

## US-3 — Record sales and daily revenue

> As a stall owner, I want to record sales so that stock and daily revenue are
> updated accurately.

Covers choosing a product, entering a quantity, the calculated total, and the
day's revenue. Error paths: zero/negative quantity and excessive quantity.

```mermaid
%%{init: {"flowchart": {"curve": "stepBefore", "nodeSpacing": 90, "rankSpacing": 110}}}%%
flowchart TB
    START(["START"]) --> LIST["ProductListScreen"]

    LIST -->|tap Sell| SELL["SellScreen<br/>product, quantity,<br/>sale date"]
    LIST -->|tap Sales| SALES["DailySalesScreen<br/>day total and<br/>sales list"]

    SELL -->|tap Confirm sale| QTY{"Quantity<br/>above 0?"}
    QTY -->|yes| STOCK{"Quantity at most<br/>stock on hand?"}
    QTY -->|no| ERR1["SellScreen<br/>Sale quantity must be<br/>greater than zero"]
    STOCK -->|no| ERR2["SellScreen<br/>Not enough stock:<br/>99 requested,<br/>3 on hand"]

    ERR1 -->|fix and retry| SELL
    ERR2 -->|fix and retry| SELL

    STOCK -->|yes| OK["Sale recorded<br/>stock reduced,<br/>total added to revenue"]
    OK -->|tap View sales| SALES
    SALES -->|tap Back| END(["END"])
```

**Acceptance criteria mapping**

| Criterion | Where it happens |
|---|---|
| Total = quantity × selling price | `Sale.total` shown on `SellScreen` and on each row of `DailySalesScreen` |
| Rejects zero/negative quantity | the `Quantity above 0?` decision |
| Rejects excessive quantity | the stock check in `SalesService.sell` / `takeFromStock` |
| Success reduces stock, raises revenue | stock decrement plus `SalesService.dayTotal` |
| Failure changes neither | both rejected branches return to the form before any state changes |
