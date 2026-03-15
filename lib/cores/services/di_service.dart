import 'package:get_it/get_it.dart';
import 'package:mepov/cores/request/category_request.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/credit_request.dart';
import 'package:mepov/cores/request/customer_request.dart';
import 'package:mepov/cores/request/dashboard_request.dart';
import 'package:mepov/cores/request/expense_request.dart';
import 'package:mepov/cores/request/launch_request.dart';
import 'package:mepov/cores/request/movement_request.dart';
import 'package:mepov/cores/request/payment_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/refund_item_request.dart';
import 'package:mepov/cores/request/refund_request.dart';
import 'package:mepov/cores/request/sale_item_request.dart';
import 'package:mepov/cores/request/sale_product_request.dart';
import 'package:mepov/cores/request/sale_request.dart';
import 'package:mepov/cores/request/session_request.dart';
import 'package:mepov/cores/request/transaction_history_request.dart';
import 'package:mepov/cores/request/user_request.dart';
import 'package:mepov/features/app/controller/app_controller.dart';
import 'package:mepov/features/auth/controller/auth_controller.dart';
import 'package:mepov/features/cashier/controller/cashier_controller.dart';
import 'package:mepov/features/credit/controller/credit_controller.dart';
import 'package:mepov/features/customer/controller/customer_controller.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';
import 'package:mepov/features/expense/controller/expense_controller.dart';
import 'package:mepov/features/launch/controller/launch_controller.dart';
import 'package:mepov/features/movement/controller/movement_controller.dart';
import 'package:mepov/features/payment/controller/payment_controller.dart';
import 'package:mepov/features/products/controller/category_controller.dart';
import 'package:mepov/features/products/controller/product_controller.dart';
import 'package:mepov/features/refund/controller/refund_controller.dart';
import 'package:mepov/features/sale/cart/controller/cart_controller.dart';
import 'package:mepov/features/sale/home/controller/sale_controller.dart';
import 'package:mepov/features/sale/product/controller/sale_product_controller.dart';
import 'package:mepov/features/sale/transaction/controller/transaction_controller.dart';
import 'package:mepov/features/transaction_history/controller/transaction_history_controller.dart';
import 'package:mepov/features/stats/controller/stats_controller.dart';
import 'package:mepov/cores/request/purchase_order_item_request.dart';
import 'package:mepov/cores/request/purchase_order_request.dart';
import 'package:mepov/cores/request/supplier_request.dart';
import 'package:mepov/cores/services/backup_service.dart';
import 'package:mepov/features/purchase_order/controller/purchase_order_controller.dart';
import 'package:mepov/features/supplier/controller/supplier_controller.dart';
import 'package:mepov/features/user/controller/user_controller.dart';

/// ─────────────────────────────────────────────
///  SERVICE LOCATOR
/// ─────────────────────────────────────────────
///
/// Système d'injection de dépendances pour Mepov
///
/// Utilisation :
///   - Initialisation : `await DIService.init();`
///   - Récupération : `sl<AuthController>()`
///
/// ─────────────────────────────────────────────

final GetIt sl = GetIt.instance;

class DIService {
  DIService._();

  static Future<void> init() async {
    // ─── REQUEST LAYER (Data Access) ────────────────────────────────

    // Products
    sl.registerLazySingleton<ProductRequest>(() => ProductRequest());
    sl.registerLazySingleton<CategoryRequest>(() => CategoryRequest());

    // Sales
    sl.registerLazySingleton<SaleRequest>(() => SaleRequest());
    sl.registerLazySingleton<SaleItemRequest>(() => SaleItemRequest());
    sl.registerLazySingleton<SaleProductRequest>(() => SaleProductRequest());

    // Customers
    sl.registerLazySingleton<CustomerRequest>(() => CustomerRequest());

    // Payments
    sl.registerLazySingleton<PaymentRequest>(() => PaymentRequest());

    // Cashier
    sl.registerLazySingleton<CashierRequest>(() => CashierRequest());

    // Expenses
    sl.registerLazySingleton<ExpenseRequest>(() => ExpenseRequest());

    // Credits
    sl.registerLazySingleton<CreditRequest>(() => CreditRequest());

    // Movements
    sl.registerLazySingleton<MovementRequest>(() => MovementRequest());

    // Refunds
    sl.registerLazySingleton<RefundRequest>(() => RefundRequest());
    sl.registerLazySingleton<RefundItemRequest>(() => RefundItemRequest());

    // Users & Auth
    sl.registerLazySingleton<UserRequest>(() => UserRequest());
    sl.registerLazySingleton<SessionRequest>(() => SessionRequest());

    // Dashboard
    sl.registerLazySingleton<DashboardRequest>(() => DashboardRequest());

    // Transaction History
    sl.registerLazySingleton<TransactionHistoryRequest>(() => TransactionHistoryRequest());

    // Launch
    sl.registerLazySingleton<LaunchRequest>(() => LaunchRequest());

    // ─── CONTROLLER LAYER (Business Logic) ──────────────────────────

    // App
    sl.registerLazySingleton<AppController>(() => AppController());

    // Auth
    sl.registerLazySingleton<AuthController>(() => AuthController());

    // Products
    sl.registerLazySingleton<ProductController>(() => ProductController());
    sl.registerLazySingleton<CategoryController>(() => CategoryController());

    // Refunds
    sl.registerLazySingleton<RefundController>(() => RefundController());

    // Sales
    sl.registerLazySingleton<TransactionController>(() => TransactionController());
    sl.registerLazySingleton<CartController>(() => CartController());
    sl.registerLazySingleton<SaleController>(() => SaleController());
    sl.registerLazySingleton<SaleProductController>(() => SaleProductController());

    // Customers
    sl.registerLazySingleton<CustomerController>(() => CustomerController());

    // Payments
    sl.registerLazySingleton<PaymentController>(() => PaymentController());

    // Cashier
    sl.registerLazySingleton<CashierController>(() => CashierController());

    // Expenses
    sl.registerLazySingleton<ExpenseController>(() => ExpenseController());

    // Credits
    sl.registerLazySingleton<CreditController>(() => CreditController());

    // Movements
    sl.registerLazySingleton<MovementController>(() => MovementController());

    // Dashboard
    sl.registerLazySingleton<DashboardController>(() => DashboardController());

    // Transaction History
    sl.registerLazySingleton<TransactionHistoryController>(() => TransactionHistoryController());

    // Stats
    sl.registerLazySingleton<StatsController>(() => StatsController());

    // Users
    sl.registerLazySingleton<UserController>(() => UserController());

    // Launch
    sl.registerLazySingleton<LaunchController>(() => LaunchController());

    // Suppliers & Purchase Orders
    sl.registerLazySingleton<SupplierRequest>(() => SupplierRequest());
    sl.registerLazySingleton<PurchaseOrderRequest>(() => PurchaseOrderRequest());
    sl.registerLazySingleton<PurchaseOrderItemRequest>(() => PurchaseOrderItemRequest());
    sl.registerLazySingleton<SupplierController>(() => SupplierController());
    sl.registerLazySingleton<PurchaseOrderController>(() => PurchaseOrderController());

    // Backup
    sl.registerLazySingleton<BackupService>(() => BackupService());
  }

  /// Reset pour les tests
  static Future<void> reset() async {
    await sl.reset();
    await init();
  }

  /// Drop all registrations (pour tests uniquement)
  static Future<void> drop() async {
    await sl.reset();
  }
}

/// ─────────────────────────────────────────────
///  EXTENSIONS PRATIQUES
/// ─────────────────────────────────────────────

extension DIExtension on GetIt {
  /// Récupère un controller par type
  T controller<T extends Object>() => get<T>();

  /// Récupère un request par type
  T request<T extends Object>() => get<T>();

  /// Vérifie si un type est enregistré
  bool has<T extends Object>() => isRegistered<T>();
}

/// ─────────────────────────────────────────────
///  HELPERS
/// ─────────────────────────────────────────────

/// Raccourci pour récupérer un controller
T ctrl<T extends Object>() => sl.get<T>();

/// Raccourci pour récupérer un request
T req<T extends Object>() => sl.get<T>();

/// Raccourci pour vérifier si un type est enregistré
bool hasDI<T extends Object>() => sl.isRegistered<T>();
