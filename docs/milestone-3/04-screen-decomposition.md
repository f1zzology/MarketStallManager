# 2.1 Screen Decomposition

How each wireframe becomes Flutter widgets. One top-level widget per screen,
then sections with a single responsibility each. Shared widgets from
[2.2](05-reusable-widgets.md) are written in `SHARED` form.

Naming: `…Screen` for a view, `…Section` / `…Card` / `…Tile` / `…Bar` /
`…Dialog` for sub-widgets.

---

## ProductListScreen

```text
ProductListScreen
├── AppBar
│   ├── Title ("Products")
│   └── AppButton ("Sell")                    SHARED
├── ProductSearchField                        SHARED (AppTextField)
├── Expanded → ListView
│   └── ProductTile (repeated)                SHARED
│       ├── name, price
│       ├── "8 of 40 on shelf · 20%"
│       ├── StockLevelBar
│       └── LowStockBadge (only when isLowStock)
├── AddProductButton (AppButton, outlined)    SHARED
└── AppBottomNavigation                       SHARED
```

## ProductDetailScreen

```text
ProductDetailScreen
├── AppBar
│   ├── BackButton
│   ├── Title (product name)
│   └── ProductIdLabel (short form, monospace)
├── ListView
│   ├── PriceCard
│   │   ├── Label ("Selling price")
│   │   ├── PriceText
│   │   └── AppButton ("Change price")        SHARED
│   ├── StockCard
│   │   ├── Label ("On shelf")
│   │   ├── StockQuantityText ("8")
│   │   ├── CapacityText ("of 40 shelf capacity")
│   │   ├── StockLevelBar (quantity / capacity)
│   │   ├── ThresholdText ("Warns at 12 or fewer")
│   │   ├── LowStockBadge (conditional)
│   │   └── AppButton ("Restock")             SHARED
│   ├── SectionHeader ("Restock history")
│   └── RestockHistoryList
│       └── RestockHistoryTile (repeated: date, quantity)
└── ActionFooter
    ├── AppButton ("Edit product")            SHARED
    └── AppButton ("Delete product")          SHARED
```

## ProductFormScreen (add)

One screen for add and edit; `initialProduct` decides which. In add mode the
name is editable and the warn line is previewed from capacity.

```text
ProductFormScreen
├── AppBar
│   ├── BackButton
│   └── Title ("Add product")
├── Form
│   ├── ErrorBanner (conditional)             SHARED
│   ├── AppTextField ("Product name")         SHARED
│   ├── AppTextField ("Price ($)", numeric)   SHARED
│   ├── AppTextField ("Shelf capacity", numeric)  SHARED
│   └── ThresholdPreview (dashed, read-only)
│       ├── Label ("Low-stock warning")
│       └── ThresholdText ("12 units or fewer")
└── FormActionBar
    ├── AppButton ("Save")                    SHARED
    └── AppButton ("Cancel", secondary)       SHARED
```

There is no product id field: `addProduct` generates a UUID. There is no
threshold field: it is derived from capacity.

## ProductFormScreen (edit)

Same widget with `initialProduct` set. Name and capacity are locked because no
service method changes them yet.

```text
ProductFormScreen
├── AppBar
│   ├── BackButton
│   └── Title ("Edit product")
├── Form
│   ├── ReadOnlyField ("Product name")        SHARED (AppTextField, disabled)
│   ├── ReadOnlyField ("Shelf capacity")      SHARED (AppTextField, disabled)
│   ├── ErrorBanner (conditional)             SHARED
│   ├── AppTextField ("Price ($)", numeric)   SHARED
│   └── ThresholdPreview (dashed, read-only)
└── FormActionBar
    ├── AppButton ("Save")                    SHARED
    └── AppButton ("Cancel", secondary)       SHARED
```

## DeleteProductDialog

```text
DeleteProductDialog (AlertDialog)
├── Title ("Delete product?")
├── Content (product name, "cannot be undone")
└── DialogActionBar
    ├── AppButton ("Cancel")                  SHARED
    └── AppButton ("Delete", destructive)     SHARED
```

## RestockScreen

```text
RestockScreen
├── AppBar
│   ├── BackButton
│   └── Title ("Restock")
├── ProductSummaryCard (name, current stock)
├── Form
│   ├── ErrorBanner (conditional)             SHARED
│   ├── AppTextField ("Quantity received")    SHARED
│   ├── QuickAmountBar
│   │   └── AppButton ("+12" / "fill shelf" / "+24")  SHARED
│   ├── DateField ("Delivery date")           SHARED
│   └── NewStockPreview (new stock vs capacity)
└── FormActionBar
    ├── AppButton ("Confirm restock")         SHARED
    └── AppButton ("Cancel", secondary)       SHARED
```

## LowStockScreen

```text
LowStockScreen
├── AppBar
│   ├── BackButton
│   └── Title ("Low stock")
├── SummaryBanner (how many products need restocking)
├── Expanded → ListView
│   └── LowStockTile (repeated)               SHARED (ProductTile variant)
│       ├── name
│       ├── "8 of 40 · 20% · warns at 12"
│       ├── StockLevelBar
│       └── AppButton ("Restock")             SHARED
└── AppBottomNavigation                       SHARED
```

## SellScreen

```text
SellScreen
├── AppBar
│   ├── BackButton
│   └── Title ("Record sale")
├── Form
│   ├── ProductPickerField (dropdown)         SHARED (AppTextField style)
│   ├── StockHint ("On shelf: 8 · $1.50 each")
│   ├── ErrorBanner (conditional)             SHARED
│   ├── QuantityField
│   │   └── QuantityStepper (- / +)
│   ├── DateField ("Sale date")               SHARED
│   └── TotalPreviewCard (quantity × unit price)
└── FormActionBar
    ├── AppButton ("Confirm sale")            SHARED
    └── AppButton ("Cancel", secondary)       SHARED
```

## DailySalesScreen

```text
DailySalesScreen
├── AppBar
│   └── Title ("Daily revenue")
├── DayPickerBar (previous / date / next)
├── RevenueCard
│   ├── Label ("Total revenue")
│   ├── TotalText
│   └── SaleCountText
├── SummaryRow
│   ├── SummaryStat ("Items sold")
│   ├── SummaryStat ("Products")
│   └── SummaryStat ("Avg. sale")
├── SectionHeader ("Sales today")
├── Expanded → ListView
│   └── SaleRow (repeated: product, qty × price, time, total)
└── AppBottomNavigation                       SHARED
```

## Navigation shell

```text
AppShell
├── Navigator (push/pop between screens)
└── AppBottomNavigation                       SHARED
    ├── ProductListScreen
    ├── DailySalesScreen
    └── LowStockScreen
```

Detail, form, restock and sell screens are pushed on top of the tab that opened
them, so the bottom navigation stays hidden while a form is open.
