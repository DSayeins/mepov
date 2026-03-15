# Mepov - Project Documentation

## 📋 Overview

**Mepov** is a **Point of Sale (POS) and Shop Management** desktop application built with Flutter for Windows. It enables small businesses to manage sales, inventory, customers, payments, and finances.

- **Platform:** Windows Desktop
- **Language:** French (UI)
- **Currency:** CFA Franc (XOF)
- **Database:** MySQL (local server)
- **Architecture:** Feature-First with BLoC Pattern

---

## 🏗️ Architecture

### Pattern: Feature-First + BLoC

```
lib/
├── main.dart                          # Entry point
├── cores/                             # Shared layer
│   ├── components/                    # 26 reusable widgets
│   ├── config/                        # Database, exceptions
│   ├── constantes/                    # Constants, utilities
│   ├── helpers/                       # App text, hashing
│   ├── models/                        # 19 core data models
│   └── request/                       # 18 data access repositories
└── features/                          # 15 feature modules
    ├── _template/                     # Clean Architecture template
    ├── app/                           # Main application shell
    ├── auth/                          # Authentication
    ├── cashier/                       # Cashier sessions
    ├── credit/                        # Credit management
    ├── customer/                      # Customer management
    ├── dashboard/                     # Analytics dashboard
    ├── expense/                       # Expense tracking
    ├── launch/                        # App initialization
    ├── movement/                      # Stock movements
    ├── payment/                       # Payment processing
    ├── products/                      # Product catalog
    ├── sale/                          # Sales (4 sub-modules)
    │   ├── cart/                      # Shopping cart
    │   ├── home/                      # Sale home screen
    │   ├── product/                   # Sale products
    │   └── transaction/               # Transaction handling
    ├── setting/                       # Settings (empty)
    ├── transaction_history/           # History
    └── user/                          # User management
```

### Feature Module Structure

Each feature follows this consistent pattern:

```
features/[feature_name]/
├── controller/
│   └── [feature]_controller.dart      # Business logic
└── view/
    ├── [feature]_screen.dart          # Main screen widget
    ├── bloc/
    │   ├── [feature]_bloc.dart        # State machine
    │   ├── [feature]_event.dart       # Events
    │   └── [feature]_state.dart       # States
    └── components/                    # Feature-specific widgets
```

### BLoC Pattern Flow

```
User Action → Event → BLoC → State → UI Update
```

**Example:**
```dart
// Event
final class AuthLogin extends AuthEvent {
  final Map<String, dynamic> credentials;
}

// State
final class AuthAuthenticated extends AuthState {
  final User user;
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._controller) : super(AuthInitial()) {
    on<AuthLogin>(_onLogin);
  }
}
```

---

## 🗄️ Database Schema

### Configuration
- **Host:** localhost
- **Port:** 3306
- **Database:** `mepov`

### Tables

| Table | Model | Key Fields |
|-------|-------|------------|
| **users** | `User` | id, name, username, password (bcrypt), state, role |
| **sessions** | `Session` | id, userId, time |
| **products** | `Product` | id, name, description, barcode, quantity, price, alert, date |
| **customers** | `Customer` | id, firstname, lastname, city, phone |
| **sales** | `Sale` | id, customerId, userId, brut, discount, net, status, type, remain, date |
| **sale_items** | `SaleItem` | id, productId, saleId, quantity, discount |
| **payments** | `Payment` | id, saleId, cashierId, method, amount, date, discount |
| **carts** | `Cart` | id, productId, paymentId, quantity |
| **cashiers** | `Cashier` | id, number, payment, expense, refund, total, date |
| **expenses** | `Expense` | id, cashierId, amount, date, description |
| **credits** | `Credit` | id, customerId, paymentId, paid, remain, date |
| **movements** | `Movement` | id, productId, quantity, origin, destination, type, description, date |
| **refunds** | `Refund` | id, cashierId, brut, discount, net, description, date |
| **refund_items** | `RefundItem` | id, refundId, productId, quantity |
| **launch** | `Launch` | id, state |

### Data Models Location
`lib/cores/models/` - 19 models including:
- `user.dart`, `product.dart`, `customer.dart`
- `sale.dart`, `sale_item.dart`
- `payment.dart`, `payment_summary.dart`
- `cart.dart`, `cart_data.dart`
- `cashier.dart`, `expense.dart`, `expense_summary.dart`
- `credit.dart`, `credit_data.dart`
- `movement.dart`
- `refund.dart`, `refund_item.dart`, `refund_product.dart`
- `session.dart`, `launch.dart`
- `transaction_history.dart`, `best_seller.dart`

---

## 🧭 Navigation Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Launch    │ ──→ │    Auth     │ ──→ │     App     │ ──→ │  Features   │
│   Screen    │     │   Screen    │     │   Screen    │     │   Screens   │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
```

### Main Navigation (NavigationRail)

| # | Destination | Icon | Access |
|---|-------------|------|--------|
| 1 | Dashboard (Tableau de bord) | 📊 | All users |
| 2 | Products (Articles) | 📦 | All users |
| 3 | Sales (Vente) | 🛒 | All users |
| 4 | Expenses (Dépense) | 💸 | All users |
| 5 | Cashier History | 💰 | All users |
| 6 | Credits (Crédit) | 📋 | All users |
| 7 | Users (Utilisateurs) | 👤 | Admin only |
| 8 | Logout (Déconnexion) | 🚪 | All users |

### Role-Based Access
- **Admin:** Full access to all features
- **Regular User:** Restricted from Cashier and User management

---

## 🧩 Shared Components

### UI Components (`lib/cores/components/`)

| Component | Purpose |
|-----------|---------|
| `custom_button.dart` | Generic action button |
| `custom_text_form_field.dart` | Styled text input |
| `custom_checkbox.dart` | Custom checkbox |
| `custom_cell.dart` | Table cell widget |
| `custom_snackbar.dart` | Notification |
| `success_snackbar.dart` / `error_snackbar.dart` | Status notifications |
| `custom_warning_dialog.dart` / `error_dialog.dart` / `question_dialog.dart` | Dialogs |
| `excel_button.dart` | Export to Excel |
| `not_authorized.dart` | Access denied screen |
| `text_no_data_found.dart` | Empty state |
| `large_title.dart` / `medium_title.dart` / `small_title.dart` | Typography |
| `height.dart` / `width.dart` | Spacing widgets |
| `background.dart` / `row_background.dart` | Layout containers |
| `add_button.dart` / `bin_button.dart` / `cancel_button.dart` / `history_button.dart` / `retrieve_button.dart` | Action buttons |
| `custom_circ_bar.dart` | Loading indicator |

### Utilities (`lib/cores/`)

| File | Purpose |
|------|---------|
| `constantes/convert.dart` | Currency/date formatters |
| `constantes/custom_input_decoration.dart` | Input styling |
| `constantes/validators.dart` | Date/phone validators |
| `helpers/app_text.dart` | Centralized French text strings |
| `helpers/hash.dart` | BCrypt password hashing |
| `config/exeptions/custom_exception.dart` | Custom exception class |
| `request/` | 18 repository classes for data access |

---

## 📦 Dependencies

```yaml
dependencies:
  equatable: ^2.0.5           # Value equality
  bloc: ^9.0.0                # BLoC state management
  flutter_bloc: ^9.0.0        # Flutter BLoC bindings
  font_awesome_flutter: ^10.7.0  # Icons
  fl_chart: ^1.1.1            # Charts & analytics
  intl: ^0.20.2               # Internationalization
  window_manager: ^0.5.1      # Desktop window management
  excel: ^4.0.6               # Excel export
  file_picker: ^10.3.3        # File selection
  path_provider: ^2.1.5       # File paths
  mysql_utils: ^2.1.12        # MySQL database driver
  path: ^1.9.1                # Path utilities
  bcrypt: ^1.1.3              # Password hashing

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

---

## 🎯 Features Summary

| Feature | Description |
|---------|-------------|
| **Authentication** | User login with bcrypt password hashing, session management |
| **Dashboard** | Sales analytics, best sellers, charts (fl_chart) |
| **Products** | CRUD operations, barcode support, stock alerts |
| **Sales (POS)** | Cart management, product selection, transactions |
| **Payments** | Multiple payment methods, payment tracking |
| **Customers** | Customer database with contact info |
| **Credits** | Credit/debt tracking with paid/remain amounts |
| **Expenses** | Expense tracking per cashier session |
| **Cashier** | Cash register sessions, daily summaries |
| **Movements** | Stock transfers between locations |
| **Refunds** | Product returns with refund items |
| **Transaction History** | Complete sales history |
| **User Management** | Admin-only user creation/management |
| **Excel Export** | Export data to Excel files |

---

## 🔧 Known Issues

### In `main.dart`
Duplicate providers registered:
```dart
// ProductController registered 3 times
RepositoryProvider<ProductController>(...)
// AppController registered 2 times
RepositoryProvider<AppController>(...)
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ^3.10.0
- MySQL Server running on localhost:3306
- Database `mepov` created with all tables

### Run the App
```bash
flutter pub get
flutter run -d windows
```

### Build for Windows
```bash
flutter build windows
```

---

## 📝 Development Guidelines

### Adding a New Feature
1. Create feature folder under `lib/features/[feature_name]/`
2. Follow the pattern: `controller/`, `view/bloc/`, `view/components/`
3. Add BLoC event/state classes extending `Equatable`
4. Create repository in `lib/cores/request/`
5. Add model in `lib/cores/models/`
6. Register providers in `main.dart`
7. Add navigation in `AppScreen`

### Naming Conventions
- **Files:** snake_case (e.g., `product_controller.dart`)
- **Classes:** PascalCase (e.g., `ProductBloc`)
- **BLoC Events:** PascalCase with verb (e.g., `ProductLoad`, `ProductCreate`)
- **BLoC States:** PascalCase (e.g., `ProductLoading`, `ProductLoaded`)

---

## 📂 Key Files Reference

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry, BLoC providers |
| `lib/features/launch/views/launch_screen.dart` | Initial screen |
| `lib/features/auth/view/auth_screen.dart` | Login screen |
| `lib/features/app/view/app_screen.dart` | Main shell with NavigationRail |
| `lib/features/dashboard/view/dashboard_screen.dart` | Dashboard |
| `lib/cores/helpers/app_text.dart` | All French UI text |
| `lib/cores/config/database/mysql_utils_config.dart` | DB connection |

---

*Last updated: March 7, 2026*
