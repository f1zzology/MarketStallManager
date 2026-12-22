# 2.2 Reusable Widgets

Widgets used on two or more screens. All live in `lib/ui/shared/`, separate
from the screen folders (`lib/ui/screens/…`) and their screen-specific widgets.

## Summary

| Widget                  | Used in                                                                                                                                                                     | Parameters                                                                               |
| ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `AppButton`           | `ProductListScreen`, `ProductDetailScreen`, `ProductFormScreen`, `DeleteProductDialog`, `RestockScreen`, `LowStockScreen`, `SellScreen`, `DailySalesScreen` | `label`, `onPressed`, `variant`, `isEnabled`                                     |
| `AppTextField`        | `ProductListScreen`, `ProductFormScreen`, `RestockScreen`, `SellScreen`                                                                                             | `label`, `controller`, `errorText`, `keyboardType`, `isEnabled`                |
| `ProductTile`         | `ProductListScreen`, `LowStockScreen`, `SellScreen`                                                                                                                   | `name`, `price`, `quantity`, `capacity`, `isLowStock`, `onTap`, `trailing` |
| `ErrorBanner`         | `ProductFormScreen`, `RestockScreen`, `SellScreen`, `DeleteProductDialog`                                                                                           | `message`                                                                              |
| `AppBottomNavigation` | `ProductListScreen`, `DailySalesScreen`, `LowStockScreen`                                                                                                             | `currentIndex`, `onTap`                                                              |
| `StockLevelBar`       | `ProductListScreen`, `LowStockScreen`, `ProductDetailScreen`                                                                                                          | `quantity`, `capacity`, `height`                                                   |

## Folder layout

```text
lib/ui/
├── shared/
│   ├── app_button.dart
│   ├── app_text_field.dart
│   ├── product_tile.dart
│   ├── error_banner.dart
│   └── app_bottom_navigation.dart
└── screens/
    ├── product_list/
    │   ├── product_list_screen.dart
    │   └── add_product_button.dart
    ├── product_detail/
    │   ├── product_detail_screen.dart
    │   ├── price_card.dart
    │   ├── stock_card.dart
    │   └── restock_history_tile.dart
    ├── product_form/
    │   ├── product_form_screen.dart
    │   └── form_action_bar.dart
    ├── restock/
    │   ├── restock_screen.dart
    │   └── quick_amount_bar.dart
    ├── low_stock/
    │   ├── low_stock_screen.dart
    │   └── stock_level_bar.dart
    ├── sell/
    │   ├── sell_screen.dart
    │   └── total_preview_card.dart
    └── daily_sales/
        ├── daily_sales_screen.dart
        └── sale_row.dart
```

## Details

### AppButton

The single button used everywhere, so pressed, disabled and destructive states
are defined once.

|            |                                                                                                                                                                                          |
| ---------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Used in    | `ProductListScreen`, `ProductDetailScreen`, `ProductFormScreen`, `DeleteProductDialog`, `RestockScreen`, `LowStockScreen`, `SellScreen`, `DailySalesScreen` (day picker) |
| Parameters | `label` (String), `onPressed` (VoidCallback?), `variant` (`primary` / `secondary` / `destructive` / `outlined`, default `primary`), `isEnabled` (bool, default true)   |

### AppTextField

Every input field in the app: product fields, restock quantity, sale quantity,
search. Shows its own validation message under the field.

|            |                                                                                                                                                                         |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Used in    | `ProductListScreen` (search), `ProductFormScreen` (three fields, two locked in edit mode), `RestockScreen` (quantity), `SellScreen` (quantity)                  |
| Parameters | `label` (String), `controller` (TextEditingController), `errorText` (String?), `keyboardType` (TextInputType, default text), `isEnabled` (bool, default true) |

### ProductTile

One product rendered as a list row. The same widget covers the full product
list, the low-stock list and the product picker.

|            |                                                                                                                                                                                                           |
| ---------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Used in    | `ProductListScreen`, `LowStockScreen`, `SellScreen` (picker rows)                                                                                                                                   |
| Parameters | `name` (String), `priceInCents` (int), `quantity` (int), `capacity` (int), `isLowStock` (bool), `onTap` (VoidCallback?), `trailing` (Widget? — the restock button on the low-stock screen) |

The row shows `8 of 40 on shelf · 20%` rather than a bare quantity, because a
quantity alone does not say whether it is a lot. The id is not shown: it is a
UUID.

### StockLevelBar

The proportional bar on a product row: width = `quantity / capacity`, clamped
at 100%. Shared by `ProductTile`, `LowStockTile` and the detail screen's stock
card, so "how full is the shelf" looks the same everywhere.

|            |                                                                        |
| ---------- | ---------------------------------------------------------------------- |
| Used in    | `ProductListScreen`, `LowStockScreen`, `ProductDetailScreen`     |
| Parameters | `quantity` (int), `capacity` (int), `height` (double, default 6) |

### ErrorBanner

The validation message block shown at the top of a form after a rejected
action. Text comes straight from the service exception.

|            |                                                                                                  |
| ---------- | ------------------------------------------------------------------------------------------------ |
| Used in    | `ProductFormScreen`, `RestockScreen`, `SellScreen`, `DeleteProductDialog` (warning text) |
| Parameters | `message` (String)                                                                             |

### AppBottomNavigation

Three-tab bar for the screens reachable from the bottom of the app.

|            |                                                                 |
| ---------- | --------------------------------------------------------------- |
| Used in    | `ProductListScreen`, `DailySalesScreen`, `LowStockScreen` |
| Parameters | `currentIndex` (int), `onTap` (ValueChanged<int></int>)     |
