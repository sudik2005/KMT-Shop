# KMT Shop — Technical Architecture & Implementation Documentation

> **Application Name:** KMT Shop  
> **Framework:** Flutter (Dart)  
> **State Management:** Riverpod (`flutter_riverpod`)  
> **Local Database:** Hive (`hive_flutter`)  
> **API Provider:** [Fake Store REST API](https://fakestoreapi.com)  

---

## 1. Executive Summary & Architecture Overview

**KMT Shop** is a state-of-the-art e-commerce mobile application built with Flutter following **Clean Architecture** principles. It communicates with the Fake Store REST API to render live product catalogs, category filters, product details, user authentication, and shopping cart persistence.

The codebase is organized into three main architectural layers:

```text
lib/
├── core/                   # Infrastructure & Cross-Cutting Concerns
│   ├── constants/          # App-wide configuration, endpoints, & theme tokens
│   ├── network/            # ApiClient HTTP wrapper & custom Exception hierarchy
│   └── utils/              # Functional Result monad (Success / Failure)
│
├── data/                   # Data Layer (Models & Data Sources)
│   ├── models/             # Product, Rating, CartItem, AppUser, UserAddress, GeoLocation
│   └── services/           # ApiClient interactions, AuthService, ProductService, StorageService
│
└── presentation/           # Presentation Layer (UI & State)
    ├── app.dart            # Main Shell Scaffold & Liquid Glass Bottom Navigation Bar
    ├── providers/          # Riverpod StateNotifiers & AsyncNotifier Providers
    ├── screens/            # Home, Search, Cart, Product Detail, Profile, Login, Sign Up
    └── widgets/            # LiquidGlassContainer, LiquidToast, ProductCard, QuantitySelector
```

---

## 2. Design System & Liquid Glass Aesthetics

The UI follows a **Liquid Glass & Gemstone Accent Design System**:

- **Radial Ambient Background:**
  `RadialGradient(center: Alignment(-1.0, -1.0), colors: [#FDEBD8, #FFF8F6, #E3EFFB])`
  This subtle warm peach to crisp ice-blue gradient flows across all screens under transparent scaffolding.

- **Liquid Glass Container (`LiquidGlassContainer`):**
  Constructed with `BackdropFilter` (blur 24 to 32px), translucent white fill (`rgba(255, 255, 255, 0.45)`), specular white rim highlights (`rgba(255, 255, 255, 0.65)`), and ambient dropshadows.

- **Warm Gemstone Palette:**
  - **Primary Accent:** Warm Orange (`#FF7A3C` & `#A43D00`)
  - **Text Primary:** Deep Charcoal (`#2B2430`)
  - **Text Muted:** Soft Taupe (`#6B6570`)
  - **Glass Surface:** Pure Ice White (`#FFFFFF`) with high blur transparency

- **Custom Liquid Glass Toast (`LiquidToast`):**
  - Replaced standard Flutter heavy dark snackbars with auto-dismissing floating frosted glass pill notifications (`duration: 1.8s`).
  - Auto-clears any existing toasts (`ScaffoldMessenger.clearSnackBars()`) to **prevent notifications from getting stuck or stacking up**.
  - Positioned with `bottom: 100` margin to float cleanly above the bottom navigation pill.

---

## 3. Data Persistence & Offline Strategy (Hive Local Storage)

The application uses **Hive** (`StorageService`) for lightning-fast key-value disk persistence across app restarts:

| Hive Box Name | Key | Description / Purpose | Offline Behavior |
| :--- | :--- | :--- | :--- |
| `session_box` | `auth_token`<br>`auth_user` | Persists user JWT authentication token and `AppUser` profile. | On app start, checks Hive. If token exists, skips login and boots directly to Home Screen logged in as **Kidus**. |
| `cart_box` | `cart_items` | Persists all shopping cart items, quantities, and item options. | Every cart addition, quantity change, or item removal is instantly synced to disk. Cart items remain 100% saved when app is restarted. |
| `products_box` | `cached_products`<br>`cached_categories` | Offline-first disk cache of full product catalog and category list. | On live API failure or offline state (no internet), `ProductService` automatically falls back to local Hive cache. Products load instantly without showing an error screen. |

---

## 4. Network Layer & Error Handling (`ApiClient`)

The application features a generic, strongly typed network client (`ApiClient`) communicating over HTTPS:

```text
                            ┌────────────────┐
                            │   API Client   │
                            └───────┬────────┘
                                    │
                       HTTP Request (GET/POST/PUT)
                                    │
                ┌───────────────────┴───────────────────┐
                ▼                                       ▼
       Success Response                         Network/HTTP Error
                │                                       │
     Success(T data)                          Failure(Exception)
```

- **Functional `Result<T>` Pattern:** Methods return either `Success(data)` or `Failure(exception)` ensuring safe error handling without uncaught runtime crashes.
- **Custom Exceptions:** `NetworkException`, `ServerException`, `UnauthorizedException`, `NotFoundException`.

---

## 5. State Management Architecture (Riverpod)

The app leverages **Flutter Riverpod** for declarative, reactive state management:

1. **`authProvider` (`StateNotifier<AuthState>`)**:
   - Manages authentication status (`unauthenticated`, `authenticating`, `authenticated`, `error`).
   - Controls login session, user profile restoration, and logout.

2. **`cartProvider` (`StateNotifier<CartState>`)**:
   - Manages cart state (`items`, `totalAmount`, `itemCount`).
   - Encapsulates `addProduct()`, `removeProduct()`, `updateQuantity()`, `clearCart()`.
   - Auto-syncs state changes to `StorageService` Hive disk storage.

3. **`productListProvider` (`FutureProvider<List<Product>>`)**:
   - Fetches product catalog asynchronously from `ProductService`.

4. **`categoriesProvider` (`FutureProvider<List<String>>`)**:
   - Fetches available categories (`electronics`, `jewelery`, `men's clothing`, `women's clothing`).

5. **`selectedCategoryProvider` (`StateProvider<String?>`)**:
   - Tracks current category filter selection (`null` for "All Objects").

6. **`visibleProductsProvider` (`Provider<AsyncValue<List<Product>>>`)**:
   - Computes filtered product list by combining `productListProvider` and `selectedCategoryProvider`.

7. **`bottomNavIndexProvider` (`StateProvider<int>`)**:
   - Synchronizes current tab index (`0: Home`, `1: Search`, `2: Cart`, `3: Profile`) across screens.

---

## 6. Screen & Feature Walkthrough

### A. Login & Sign Up Screens (`login_screen.dart`, `signup_screen.dart`)
- **Uniform User Profile:** Default demo credential username set to **`Kidus`**.
- **Credentials Callout:** Prominently displays `User: Kidus | Pass: 83r5^_`.
- **API Mapping:** Maps `Kidus` seamlessly to Fake Store API auth (`mor_2314`) to acquire a valid JWT token while preserving **`Kidus Morrison`** (`kidus@gmail.com`) as the display profile across all screens.
- **Sign Up Page:** Fully functional sign up UI with full name, email, username, and password fields.

### B. Home Screen (`home_screen.dart`)
- **Header:** Live greeting `Welcome back, Kidus` with initial avatar badge **`K`**.
- **Category Filter Pills:** Horizontal scroll bar featuring `All Objects`, `ELECTRONICS`, `JEWELERY`, `MEN'S CLOTHING`, `WOMEN'S CLOTHING`.
- **Trending Products:** Vertical grid/list of product cards showing real image, title, price, category badge, rating, and quick `+` add-to-cart button.

### C. Search Screen (`search_screen.dart`)
- **Real Recent Search Chips:** Contains store terms (`Fjallraven`, `Cotton Jacket`, `Mens Casual`, `Solid Gold`, `SanDisk`, `SSD`).
- **Interactive Trending Categories:** Tapping any category card switches active view and displays category products with a category filter bar.
- **Live Search Input:** Instant title search with clear button.

### D. Category-Smart Product Detail Screen (`product_detail_screen.dart`)
- **Category-Smart Variations:**
  - **Clothing:** Size selection pills (`S`, `M`, `L`, `XL`, `XXL`).
  - **Jewelery:** Metal finish pills (`18K Yellow Gold`, `Platinum`, `Rose Gold`).
  - **Electronics:** Colorway pills (`Space Gray`, `Silver`, `Midnight`).
- **Bento Specification Cards:** Category-tailored spec grid (e.g. Material/Fit/Care for apparel, Processor/Warranty/Ports for tech).
- **Quantity Selector:** Stepper buttons with liquid glass backdrop.
- **Add to Cart Integration:** Triggers floating `LiquidToast` notification with `VIEW CART` action.

### E. Shopping Cart Screen (`cart_screen.dart`)
- **Item Stepper:** Increase/decrease quantity or swipe to delete.
- **Order Summary:** Displays Subtotal, Shipping (Free), Taxes, and Total.
- **Floating Bar Clearance:** Order summary bottom margin set to `110` (`EdgeInsets.fromLTRB(16, 0, 16, 110)`) so "Proceed to Checkout" button sits completely above the floating liquid glass navigation bar.
- **Order Confirmation:** Triggers success modal and clears cart.

### F. Profile Screen (`profile_screen.dart`)
- **Uniform User Identity:** Displays **`Kidus Morrison`**, **`kidus@gmail.com`**, and initial avatar **`K`**.
- **Account Actions:** Interactive modals for Order History, Shipping Addresses, Payment Methods, and Settings.
- **Logout:** Confirmation modal to clear session token.

### G. Shell Navigation (`app.dart`)
- **Floating Navigation Bar:** Frosted glass pill navbar floating above transparent screen content with tab switching connected to `bottomNavIndexProvider`.

---

## 7. Challenge Requirements Verification Matrix

| Requirement | Implementation Status | Technical Details |
| :--- | :--- | :--- |
| **User Login (using API)** | ✅ COMPLETED | Calls `/auth/login` endpoint via `AuthService` & saves JWT token in Hive. |
| **Display all products** | ✅ COMPLETED | Fetched from `/products` via `ProductService` & rendered in responsive grid. |
| **Product details page** | ✅ COMPLETED | `ProductDetailScreen` with dynamic category specs & variations. |
| **Browse by category** | ✅ COMPLETED | Filter pills on Home & Search screens querying `/products/category/{category}`. |
| **Search by title** | ✅ COMPLETED | Real-time title search filtering on `SearchScreen`. |
| **Shopping cart with quantity** | ✅ COMPLETED | `CartProvider` managing quantities, add/remove, and total price calculation. |
| **Local cart persistence** | ✅ COMPLETED | Cart state serialized to `cart_box` in Hive disk storage. |
| **User profile page** | ✅ COMPLETED | Queries `/users` endpoint & renders profile info for **Kidus Morrison**. |
| **Loading / Error / Empty states** | ✅ COMPLETED | Custom `LoadingWidget`, `ErrorStateWidget`, and `EmptyStateWidget`. |
| **Responsive UI** | ✅ COMPLETED | Flexible layouts, adaptative grids, and safe area padding for all device screen sizes. |
| **State Management** | ✅ COMPLETED | **Riverpod** (`StateNotifierProvider`, `FutureProvider`, `Provider`). |
| **Offline Caching** | ✅ COMPLETED | Catalog & categories cached locally in Hive `products_box` for offline viewing. |

---
*Documentation compiled for KMT Shop Flutter Application.*
