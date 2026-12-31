# ANGKORA POS

A responsive Flutter point-of-sale application supporting mobile, tablet, and
desktop layouts with adaptive navigation, searchable product catalog, working
cart, payment checkout, and Riverpod-powered product CRUD.

## AI agent instructions

- Use **Riverpod** (`flutter_riverpod` with `@riverpod` code generation via `riverpod_annotation`, `riverpod_generator`, and `build_runner`) for all state management.
- Do **not** use `keepAlive: true` on Riverpod providers unless explicitly requested (use plain `@riverpod` / auto-dispose by default).
- Keep data models as plain, human-readable Dart classes (do not use `freezed`).
- Name form/input models with the `Mod` suffix (for example, `ProductMod`).
- Do **not** use abstract repository classes — keep CRUD logic simple and direct inside `@riverpod` notifiers.
- Do not test the application after changing code.
- Do not run git commands (commit, push, branch, etc.) unless explicitly requested by the user.
- Run `flutter analyze` after code changes without asking.

## Run

```powershell
flutter pub get
dart run build_runner build
flutter run
```

## API base URLs

Set the URLs in `lib/core/config/api_config.dart` and define shared route
paths in `lib/core/config/api_endpoints.dart`. Set `isDevelopment` to
`true` for the development URL or `false` for the production URL. Replace the
production placeholder with your deployed HTTPS API URL before shipping.

## Navigation

- **Mobile (`< 600px`)**: `AppBar` with slide-out `Drawer` (no bottom tab bar).
- **Tablet (`600px – 1099px`)**: Collapsible/expandable icon sidebar.
- **Desktop (`>= 1100px`)**: Extended sidebar (collapsible).

## Code structure

- `lib/main.dart` — application entry point (`ProviderScope` + `MaterialApp.router`).
- `lib/core/config/` — API base URL configuration (`api_config.dart`), shared route paths (`api_endpoints.dart`), and global API exception (`api_exception.dart`).
- `lib/core/router/` — `GoRouter` configuration with `ShellRoute` (`app_router.dart`).
- `lib/core/layout/` — shared responsive breakpoints (`AppBreakpoints`).
- `lib/core/theme/` — shared Material 3 theme (`PosTheme`).
- `lib/core/widgets/` — reusable widgets (`AdminTopBar`, `showGentleDialog`).
- `lib/features/shell/` — responsive `AppShell`, `SidebarNav`, `AppDestination`, and placeholder pages.
- `lib/features/pos/` — Point of Sale screen (adaptive split view on wide screens, floating cart bar + modal sheet on narrow screens), cart/order state, sample catalog, and checkout dialog.
- `lib/features/products/` — Product CRUD separated into:
  - `models/product_mod.dart` — `ProductMod` form payload model and color/icon presets.
  - `logic/product_fake_api.dart` — concrete `ProductFakeApi` simulating REST calls (`GET`, `POST`, `PUT`, `DELETE`) with network latency and HTTP-like `ProductApiException` errors.
  - `logic/product_providers.dart` (+ `.g.dart`) — async `@riverpod` `ProductList` notifier (`AsyncValue<List<Product>>` with loading/error/refresh states), search query, category filter, and derived `filteredProductList`.
  - `ui/products_page.dart` & `ui/widgets/` — responsive product management table/cards with loading spinner, error retry, refresh button, add/edit dialog (with saving spinner), and delete confirmation dialog.
- `lib/features/tables/` — Table CRUD separated into:
  - `models/table_info.dart` / `table_mod.dart` — table record and form payload (`name`, `seats`, `status`).
  - `logic/table_fake_api.dart` — concrete `TableFakeApi` simulating REST calls (`GET`, `POST`, `PUT`, `DELETE`) with latency and `ApiException` errors.
  - `logic/table_providers.dart` (+ `.g.dart`) — async `@riverpod` `TableList` notifier, search query, and derived `filteredTableList`.
  - `ui/tables_page.dart` & `ui/widgets/` — responsive table management table/cards with loading spinner, error retry, refresh button, add/edit dialog, and delete confirmation dialog.

Products created, edited, or deleted in **Inventory** update the **Point of
Sale** catalog immediately because both read from `productListProvider`.
Product CRUD uses `ProductFakeApi` with simulated network latency and in-memory
data. Changes reset when the app restarts; replace the methods in
`ProductFakeApi` with real `http` calls using `ApiConfig.baseUrl` when your
`HubApi` backend is ready.
