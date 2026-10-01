abstract class AppRoutes {
  static const launch = '/';
  static const serverConfig = '/server-config';
  static const login = '/login';
  static const auth = '/auth';
  static const firstSetup = '/first-setup';
  static const shopSelect = '/shop-select';

  // ── Shell routes ──────────────────────
  static const home = '/home';
  static const products = '/products';
  static const productMovements = '/products/:id/movements';
  static String productMovementsOf(String id) => '/products/$id/movements';
  static const sales = '/sales';
  static const clients = '/clients';
  static const credits = '/credits';
  static const expenses = '/expenses';
  static const cashier = '/cashier';
  static const transfers = '/transfers';
  static const users = '/users';
  static const logs = '/logs';
  static const promotions = '/promotions';
  static const backup = '/backup';
}
