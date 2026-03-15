# Dependency Injection - Mepov

## 📋 Vue d'ensemble

Mepov utilise un système d'**Injection de Dépendances (DI)** basé sur le pattern **Service Locator** implémenté avec le package [`get_it`](https://pub.dev/packages/get_it).

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    main.dart                            │
│  await DIService.init()                                 │
│  sl<Controller>() → BLoC constructors                   │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│              DIService (di_service.dart)                │
│  ┌───────────────────────────────────────────────────┐  │
│  │  Request Layer (Data Access)                      │  │
│  │  - ProductRequest, SaleRequest, UserRequest...    │  │
│  └───────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────┐  │
│  │  Controller Layer (Business Logic)                │  │
│  │  - ProductController, AuthController...           │  │
│  └───────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│                    BLoC Layer                           │
│  DashboardBloc(sl()), ProductBloc(sl())...              │
└─────────────────────────────────────────────────────────┘
```

---

## 📦 Installation

Le package est déjà configuré dans `pubspec.yaml` :

```yaml
dependencies:
  get_it: ^9.2.1
```

---

## 🔧 Configuration

### 1. Initialisation (`main.dart`)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialisation du Service Locator
  await DIService.init();
  
  runApp(...);
}
```

### 2. Enregistrement des dépendances

Les dépendances sont enregistrées dans `DIService.init()` :

```dart
class DIService {
  DIService._();

  static Future<void> init() async {
    // Request Layer
    sl.registerLazySingleton<ProductRequest>(() => ProductRequest());
    sl.registerLazySingleton<SaleRequest>(() => SaleRequest());
    
    // Controller Layer
    sl.registerLazySingleton<AppController>(() => AppController());
    sl.registerLazySingleton<AuthController>(() => AuthController());
    
    // ... autres dépendances
  }
}
```

### 3. Utilisation dans les BLoCs

```dart
// main.dart
BlocProvider<DashboardBloc>(
  create: (_) => DashboardBloc(sl()),  // Injection du controller
),
```

```dart
// dashboard_bloc.dart
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardController _controller;

  DashboardBloc(this._controller) : super(DashboardInitial()) {
    on<DashboardInit>(_onInit);
  }
}
```

---

## 📝 Registre des dépendances

### Request Layer (Data Access)

| Type | Nom | Scope |
|------|-----|-------|
| `ProductRequest` | Produits | LazySingleton |
| `SaleRequest` | Ventes | LazySingleton |
| `SaleItemRequest` | Items de vente | LazySingleton |
| `SaleProductRequest` | Produits en vente | LazySingleton |
| `CustomerRequest` | Clients | LazySingleton |
| `PaymentRequest` | Paiements | LazySingleton |
| `CashierRequest` | Caisse | LazySingleton |
| `ExpenseRequest` | Dépenses | LazySingleton |
| `CreditRequest` | Crédits | LazySingleton |
| `MovementRequest` | Mouvements | LazySingleton |
| `RefundRequest` | Remboursements | LazySingleton |
| `RefundItemRequest` | Items de remboursement | LazySingleton |
| `UserRequest` | Utilisateurs | LazySingleton |
| `SessionRequest` | Sessions | LazySingleton |
| `DashboardRequest` | Dashboard | LazySingleton |
| `TransactionHistoryRequest` | Historique | LazySingleton |
| `LaunchRequest` | Launch | LazySingleton |

### Controller Layer (Business Logic)

| Type | Nom | Scope |
|------|-----|-------|
| `AppController` | App | LazySingleton |
| `AuthController` | Authentification | LazySingleton |
| `ProductController` | Produits | LazySingleton |
| `TransactionController` | Transactions | LazySingleton |
| `CartController` | Panier | LazySingleton |
| `SaleController` | Ventes | LazySingleton |
| `SaleProductController` | Produits en vente | LazySingleton |
| `CustomerController` | Clients | LazySingleton |
| `PaymentController` | Paiements | LazySingleton |
| `CashierController` | Caisse | LazySingleton |
| `ExpenseController` | Dépenses | LazySingleton |
| `CreditController` | Crédits | LazySingleton |
| `MovementController` | Mouvements | LazySingleton |
| `DashboardController` | Dashboard | LazySingleton |
| `TransactionHistoryController` | Historique | LazySingleton |
| `UserController` | Utilisateurs | LazySingleton |
| `LaunchController` | Launch | LazySingleton |

---

## 🎯 Utilisation

### Méthode 1 : Service Locator direct

```dart
// Récupérer un controller
final authController = sl<AuthController>();

// Récupérer un request
final productRequest = sl<ProductRequest>();
```

### Méthode 2 : Extensions pratiques

```dart
// Raccourci pour controller
final authController = ctrl<AuthController>();

// Raccourci pour request
final productRequest = req<ProductRequest>();

// Vérifier si enregistré
if (hasDI<AuthController>()) {
  // ...
}
```

### Méthode 3 : Via BLoC (recommandé)

```dart
// Dans un widget
context.read<AuthBloc>().add(AuthLogin(credentials));

// Le BLoC a déjà reçu le controller via DI
BlocProvider<AuthBloc>(
  create: (_) => AuthBloc(sl()),
),
```

---

## 🔄 Cycle de vie

```
┌─────────────────┐
│  App Start      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ DIService.init()│
│  - Register all │
│    singletons   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  BLoC Creation  │
│  sl() injection │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  App Running    │
│  sl() as needed │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  App Close      │
│  (optional reset)│
└─────────────────┘
```

---

## 🧪 Tests

### Reset pour les tests

```dart
import 'package:mepov/cores/services/di_service.dart';

void main() {
  setUp(() async {
    await DIService.reset();
  });
  
  tearDown(() async {
    await DIService.drop();
  });
  
  test('Test example', () async {
    final controller = sl<AuthController>();
    // ...
  });
}
```

### Mock des dépendances

```dart
// Dans un test
sl.registerLazySingleton<AuthController>(
  () => MockAuthController()
);
```

---

## 📐 Bonnes pratiques

### ✅ À faire

1. **Toujours initialiser DI avant `runApp()`**
   ```dart
   await DIService.init();
   runApp(...);
   ```

2. **Utiliser `sl()` dans les constructors de BLoC**
   ```dart
   BlocProvider<ProductBloc>(
     create: (_) => ProductBloc(sl()),
   ),
   ```

3. **Préférer l'injection via BLoC** plutôt que l'accès direct à `sl()` dans les widgets

4. **Utiliser les extensions** pour un code plus lisible
   ```dart
   ctrl<AuthController>()  // Plus clair que sl<AuthController>()
   ```

### ❌ À éviter

1. **Ne pas appeler `sl()` dans `build()`**
   ```dart
   // ❌ MAUVAIS
   Widget build(context) {
     final controller = sl<AuthController>();
     return ...;
   }
   
   // ✅ BON
   Widget build(context) {
     return BlocBuilder<AuthBloc, AuthState>(...);
   }
   ```

2. **Ne pas créer d'instances manuellement** si DI est disponible
   ```dart
   // ❌ MAUVAIS
   final controller = AuthController();
   
   // ✅ BON
   final controller = sl<AuthController>();
   ```

3. **Éviter les dépendances circulaires**
   - Controller → Request → Controller (cercle)

---

## 🔗 Liens avec autres features

| Feature | Interaction DI |
|---------|---------------|
| `app` | `AppController` via `sl()` |
| `auth` | `AuthController` + `UserRequest` via `sl()` |
| `dashboard` | `DashboardController` + `DashboardRequest` via `sl()` |
| `products` | `ProductController` + `ProductRequest` via `sl()` |
| `sale` | Multiple controllers via `sl()` |
| `cashier` | `CashierController` + `CashierRequest` via `sl()` |

---

## 🛠️ Dépannage

### Erreur : `GetIt: Object/factory with type X is not registered`

**Cause :** La dépendance n'est pas enregistrée ou DI n'est pas initialisé.

**Solution :**
```dart
// 1. Vérifier que DIService.init() est appelé dans main()
await DIService.init();

// 2. Vérifier l'enregistrement dans di_service.dart
sl.registerLazySingleton<X>(() => X());
```

### Erreur : `Bad state: GetIt already has an instance of type X`

**Cause :** Tentative d'enregistrement multiple.

**Solution :** Utiliser `DIService.reset()` avant de réenregistrer (pour les tests).

---

## 📚 Références

- [get_it package](https://pub.dev/packages/get_it)
- [Service Locator Pattern](https://en.wikipedia.org/wiki/Service_locator_pattern)
- [Dependency Injection](https://en.wikipedia.org/wiki/Dependency_injection)

---

*Document créé le 7 mars 2026*
