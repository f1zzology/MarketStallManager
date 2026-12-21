# 1.1 User Flows

One flow chart per user story from Milestone 1. Each flow has a start, the
screens, the user actions, the decisions taken by the application, an error or
alternative path, and an end.

Decision diamonds are labeled with the condition the app checks, and the error
branches reuse the exact preconditions enforced in `lib/service/`.

## What changed from Milestone 2

The model no longer asks the owner for an id or for a low-stock number:

| Before | Now | Why |
|---|---|---|
| Owner types `Product id` (`P1`) | `InventoryService` generates a UUID | The owner cannot guess or duplicate a key |
| Owner types `Low-stock threshold` (`5`) | Owner types `Shelf capacity` (`40`) | The warning line is derived: `ceil(capacity × 30%)` |
| Any positive capacity accepted | Capacity must be above 0 | A shelf of 0 cannot hold anything |

Everything the owner types is therefore a fact about the stall, not a number
the program could work out itself.

Screen names in the flow match the wireframe names in
[02-wireframes.md](02-wireframes.md) exactly.

The charts are written in Mermaid, which GitHub, GitLab and VS Code render
directly. To export a picture, paste a block into
[mermaid.live](https://mermaid.live) or run `mmdc -i flow.mmd -o flow.png`.

---

## US-1 — Manage products

> As a stall owner, I want to manage products so that I can maintain accurate
> product information.

Covers add, view, edit the price and delete. Error paths: invalid or duplicate
name on add, non-positive price or capacity on add, non-positive price on edit.

```mermaid
%%{init: {"flowchart": {"curve": "stepBefore", "nodeSpacing": 70, "rankSpacing": 95}}}%%
flowchart TB
    START(["START"]) --> LIST["ProductListScreen<br/>name, price,<br/>'8 of 40 · 20%'"]

    LIST -->|tap Add product| FORM["ProductFormScreen<br/>name, price,<br/>shelf capacity"]

    FORM -->|tap Save| VALID{"Input valid?<br/>name filled and unused,<br/>price above 0,<br/>capacity above 0"}
    VALID -->|no| FORMERR["ProductFormScreen<br/>message above the form<br/>e.g. duplicate name"]
    FORMERR -->|fix and retry| FORM
    VALID -->|yes| SAVED["Product saved<br/>id generated,<br/>warn line = ceil(cap × 30%)"]

    SAVED --> DETAIL["ProductDetailScreen<br/>price, stock,<br/>delivery history"]

    DETAIL -->|tap Edit product| EDIT["ProductFormScreen<br/>name and capacity read-only,<br/>price editable"]
    EDIT -->|tap Save| PRICE{"Price<br/>above 0?"}
    PRICE -->|no| EDITERR["ProductFormScreen<br/>Product price must be<br/>greater than zero"]
    EDITERR -->|fix and retry| EDIT
    PRICE -->|yes| UPDATED(["END (edit)<br/>price updated,<br/>old sales keep old price"])

    DETAIL -->|tap Delete product| DIALOG["DeleteProductDialog<br/>confirm or cancel"]
    DIALOG -->|tap Cancel| DETAIL
    DIALOG -->|tap Delete| DELETED(["END (delete)<br/>product removed,<br/>past sales kept"])
```

**Decisions the app makes**

| Decision | Rejected when | Message shown |
|---|---|---|
| `Input valid?` | name blank | "Product name must not be empty" |
| `Input valid?` | name already used, any case | "A product named \"Coca-Cola Can\" already exists" |
| `Input valid?` | price ≤ 0 | "Product price must be greater than zero" |
| `Input valid?` | capacity ≤ 0 | "Shelf capacity must be greater than zero" |
| `Input valid?` | percentage outside 0–100 | "Low-stock percentage must be between 0 and 100" |
| `Price above 0?` | edited price ≤ 0 | "Product price must be greater than zero" |

The id is never validated because the owner never types one.

---

## US-2 — Track stock quantities

> As a stall owner, I want to track stock quantities so that I know when
> products need restocking.

Covers viewing quantities, the low-stock warning, and recording a delivery.
Error paths: zero or negative quantity, and a delivery that would not fit on
the shelf.

```mermaid
%%{init: {"flowchart": {"curve": "stepBefore", "nodeSpacing": 70, "rankSpacing": 95}}}%%
flowchart TB
    START(["START"]) --> LIST["ProductListScreen<br/>'8 of 40 · 20%'<br/>and a LOW STOCK badge"]

    LIST -->|tap Low stock| LOW["LowStockScreen<br/>products at or below<br/>the warning line"]
    LIST -->|tap a product| DETAIL["ProductDetailScreen<br/>stock against capacity,<br/>delivery history"]

    LOW -->|tap a row| DETAIL

    DETAIL -->|tap Restock| RESTOCK["RestockScreen<br/>quantity and date,<br/>live preview"]

    RESTOCK -->|tap Confirm restock| VALID{"Quantity<br/>above 0?"}
    VALID -->|no| ERR1["RestockScreen<br/>Restock quantity must be<br/>greater than zero"]
    VALID -->|yes| FIT{"Stock + quantity<br/>at most capacity?"}
    FIT -->|no| ERR2["RestockScreen<br/>Restocking would exceed<br/>shelf capacity of 40"]
    ERR1 -->|fix and retry| RESTOCK
    ERR2 -->|fix and retry| RESTOCK

    FIT -->|yes| DONE(["END<br/>stock raised,<br/>delivery in history"])

    LIST -->|tap Back| END2(["END<br/>no change"])
```

**Acceptance criteria mapping**

| Criterion | Where it happens |
|---|---|
| View stock quantities | "8 of 40 · 20%" on every `ProductTile` and on `ProductDetailScreen` |
| Record additional stock | `RestockScreen` → `InventoryService.restock` |
| Rejects zero/negative restock | the `Quantity above 0?` decision |
| Rejects a delivery that does not fit | the `Stock + quantity at most capacity?` decision |
| Warning at or below minimum | `StockItem.isLowStock` (quantity ≤ `ceil(capacity × 30%)`) drives the badge and `LowStockScreen` |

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

    LIST -->|tap Sell| SELL["SellScreen<br/>product, quantity,<br/>sale date, live total"]
    LIST -->|tap Revenue| SALES["DailySalesScreen<br/>day total and<br/>sales list"]

    SELL -->|tap Confirm sale| QTY{"Quantity<br/>above 0?"}
    QTY -->|yes| STOCK{"Quantity at most<br/>stock on hand?"}
    QTY -->|no| ERR1["SellScreen<br/>Sale quantity must be<br/>greater than zero"]
    STOCK -->|no| ERR2["SellScreen<br/>Not enough stock:<br/>99 requested,<br/>8 on hand"]

    ERR1 -->|fix and retry| SELL
    ERR2 -->|fix and retry| SELL

    STOCK -->|yes| OK["Sale recorded<br/>price captured,<br/>stock reduced"]
    OK -->|tap Revenue| SALES
    SALES -->|tap Back| END(["END"])
```

**Acceptance criteria mapping**

| Criterion | Where it happens |
|---|---|
| Total = quantity × selling price | `SaleRecord.total` shown on `SellScreen` and on each row of `DailySalesScreen` |
| Rejects zero/negative quantity | the `Quantity above 0?` decision |
| Rejects excessive quantity | the stock check in `SalesService.sell` / `takeFromStock` |
| Success reduces stock, raises revenue | stock decrement plus `SalesService.dayTotalInCents` |
| Failure changes neither | both rejected branches return to the form before any state changes |
| Later price edits do not rewrite history | `SaleRecord` stores `unitPrice` at the moment of sale |
