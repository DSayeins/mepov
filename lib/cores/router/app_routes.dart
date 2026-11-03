abstract class AppRoutes {
  static const launch = '/';
  static const serverConfig = '/server-config';
  static const auth = '/auth';
  static const firstSetup = '/first-setup';

  // ── Shell routes ──────────────────────
  static const home = '/home';
  static const products = '/products';

  /// Paramètre de `/products` qui ouvre la liste filtrée sur le stock faible (tableau de bord).
  static const lowStockParam = 'stock';
  static const lowStockValue = 'faible';
  static const productsLowStock = '$products?$lowStockParam=$lowStockValue';
  static const productMovements = '/products/:id/movements';
  static String productMovementsOf(String id) => '/products/$id/movements';
  static const sales = '/sales';
  static const clients = '/clients';
  static const credits = '/credits';
  static const expenses = '/expenses';
  static const closure = '/closure';
  static const cashier = '/cashier';
  static const transfers = '/transfers';
  static const users = '/users';
  static const logs = '/logs';
  static const promotions = '/promotions';
  static const backup = '/backup';
}
