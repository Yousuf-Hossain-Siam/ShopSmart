# ShopSmart

A Flutter mini shop app backed by the public [DummyJSON Products API](https://dummyjson.com/docs/products). Prices are displayed in USD.

## Requirements

- Flutter **3.50.2** (Dart **3.14.2**) was used to verify this project. The SDK constraint is `^3.14.2`.
- An internet connection is needed to load product data. No API key, `.env` file, or additional setup is required.

## Run

From the project root:

```sh
flutter pub get
flutter run
```

## State management

The app uses **Riverpod** (`flutter_riverpod`). Providers compose data sources, repositories, and use cases; `AsyncNotifier` and `AsyncValue` represent asynchronous state; and `Consumer`/`ConsumerWidget` expose provider state to the UI. This keeps asynchronous loading and errors explicit and makes state available to the screens without passing it through every widget.

## Project structure

```text
lib/
  app/                 App setup, router, theme, navigation, splash screen
  core/                API client, exceptions, shared constants and formatting
  features/
    products/
      data/            API data source, models, repository implementation
      domain/          Product entities and use cases
      presentation/    Riverpod providers, screens and widgets
    cart/
      data/            SharedPreferences data source, model and repository
      domain/          Cart entities and use cases
      presentation/    Cart provider, screen and badge
    checkout/
      domain/          Checkout total calculation
      presentation/    Checkout provider and screens
    settings/
      presentation/    Persisted theme setting and screen
test/                  Unit and widget tests
```

## Features

- Paginated two-column product grid (10 items per page), pull-to-refresh, shimmer loading, and retryable errors.
- Debounced product search (400 ms), API-loaded category chips, and an All filter.
- Product details with a swipeable image gallery, stock and pricing details, and a Hero transition from the grid.
- Persistent cart using `shared_preferences`, quantity controls, item removal, totals, and an app-bar item-count badge.
- Checkout summary with a fixed **$5** delivery fee and an order success screen.
- Connectivity status banner and persisted system/light/dark theme selection.

## Screenshots

| Home and product grid | Product details |
| --- | --- |
| <img src="docs/screenshots/home.png" alt="ShopSmart home screen with categories and product grid" width="240"> | <img src="docs/screenshots/product-details.png" alt="Product details with gallery and add-to-cart button" width="240"> |

| Cart | Checkout |
| --- | --- |
| <img src="docs/screenshots/cart.png" alt="Cart with quantity controls and subtotal" width="240"> | <img src="docs/screenshots/checkout.png" alt="Checkout summary with delivery and grand total" width="240"> |

Product data uses these DummyJSON endpoints:

- `GET /products?limit=10&skip=0` for the first page; `skip` increases for later pages.
- `GET /products/search?q={text}&limit=10&skip=0` for search.
- `GET /products/categories` for category chips.
- `GET /products/category/{slug}?limit=10&skip=0` for category results.
- `GET /products/{id}` for product details.

## Tests and checks

Run:

```sh
flutter analyze
flutter test
```

The test suite includes product model parsing, cart logic/serialization, checkout totals, and widget tests.

## Incomplete / limitations

- Checkout is a local demonstration only: it does not process payment or create a server-side order.
- Product data is not cached for offline use. The connectivity banner offers a retry, but browsing requires a network connection.
- Repository contracts are currently co-located with their data-layer implementations. This keeps the files consolidated, but means domain use cases import from the data layer; move the contracts back to `domain/repositories/` for stricter clean-architecture dependency direction.
- Tests cover core calculations, parsing, and selected widgets; they do not yet exercise complete purchase, persistence-across-process-restart, or offline flows end to end.
