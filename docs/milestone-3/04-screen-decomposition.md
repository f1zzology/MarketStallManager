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
│       ├── name, price, quantity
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
│   └── ProductIdLabel
├── ListView
│   ├── PriceCard
│   │   ├── Label ("Selling price")
│   │   ├── PriceText
│   │   └── AppButton ("Change price")        SHARED
│   ├── StockCard
│   │   ├── Label ("Stock")
│   │   ├── StockQuantityText
│   │   ├── ThresholdBar
│   │   ├── LowStockBadge (conditional)
│   │   └── AppButton ("Restock")             SHARED
│   ├── SectionHeader ("Restock history")
│   └── RestockHistoryList
│       └── RestockHistoryTile (repeated: date, quantity)
└── ActionFooter
    ├── AppButton ("Edit product")            SHARED
    └── AppButton ("Delete product")          SHARED
```

## ProductFormScreen

One screen for add and edit; `initialProduct` decides which.

```text
ProductFormScreen
├── AppBar
│   ├── BackButton
│   └── Title ("Add product" / "Edit product")
├── Form
│   ├── ErrorBanner (conditional)             SHARED
│   ├── AppTextField ("Product id")           SHARED
│   ├── AppTextField ("Product name")         SHARED
│   ├── AppTextField ("Price ($)", numeric)   SHARED
│   └── AppTextField ("Low-stock threshold")  SHARED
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
│   │   └── AppButton ("+6" / "+12" / "+24")  SHARED
│   ├── DateField ("Delivery date")           SHARED
│   └── NewStockPreview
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
│       ├── name, product id
│       ├── StockLevelBar (quantity vs minimum)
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
│   ├── StockHint ("In stock: 3 · $1.50 each")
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
│   └── Title ("Daily sales")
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
