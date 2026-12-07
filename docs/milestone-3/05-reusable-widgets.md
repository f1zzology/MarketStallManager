# 2.2 Reusable Widgets

Widgets used on two or more screens. All live in `lib/ui/shared/`, separate
from the screen folders (`lib/ui/screens/…`) and their screen-specific widgets.

## Summary

| Widget | Used in | Parameters |
|---|---|---|
| `AppButton` | `ProductListScreen`, `ProductDetailScreen`, `ProductFormScreen`, `DeleteProductDialog`, `RestockScreen`, `LowStockScreen`, `SellScreen`, `DailySalesScreen` | `label`, `onPressed`, `variant`, `isEnabled` |
| `AppTextField` | `ProductListScreen`, `ProductFormScreen`, `RestockScreen`, `SellScreen` | `label`, `controller`, `errorText`, `keyboardType`, `isEnabled` |
| `ProductTile` | `ProductListScreen`, `LowStockScreen`, `SellScreen` | `name`, `price`, `quantity`, `isLowStock`, `productId`, `onTap`, `trailing` |
| `ErrorBanner` | `ProductFormScreen`, `RestockScreen`, `SellScreen`, `DeleteProductDialog` | `message` |
| `AppBottomNavigation` | `ProductListScreen`, `DailySalesScreen`, `LowStockScreen` | `currentIndex`, `onTap` |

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

|            |                                                                                                                                                                                           |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Used in    |  `ProductListScreen`, `ProductDetailScreen`, `ProductFormScreen`, `DeleteProductDialog`, `RestockScreen`, `LowStockScreen`, `SellScreen`, `DailySalesScreen` (day picker) |
| Parameters | `label` (String), `onPressed` (VoidCallback?), `variant` (`primary` / `secondary` / `destructive` / `outlined`, default `primary`), `isEnabled` (bool, default true)    |

### AppTextField

Every input field in the app: product fields, restock quantity, sale quantity,
search. Shows its own validation message under the field.

|            |                                                                                                                                                                         |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Used in    | `ProductListScreen` (search), `ProductFormScreen` (four fields), `RestockScreen` (quantity), `SellScreen` (quantity)                                            |
| Parameters | `label` (String), `controller` (TextEditingController), `errorText` (String?), `keyboardType` (TextInputType, default text), `isEnabled` (bool, default true) |

### ProductTile

One product rendered as a list row. The same widget covers the full product
list, the low-stock list and the product picker.

|            |                                                                                                                                                                                                           |
| ---------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Used in    | `ProductListScreen`, `LowStockScreen`, `SellScreen` (picker rows)                                                                                                                                   |
| Parameters | `productId` (String), `name` (String), `price` (double), `quantity` (int), `isLowStock` (bool), `onTap` (VoidCallback?), `trailing` (Widget? — the restock button on the low-stock screen) |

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
