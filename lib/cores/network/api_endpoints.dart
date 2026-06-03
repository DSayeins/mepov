abstract class ApiEndpoints {
  // ── Auth ──────────────────────────────────
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';

  // ── Shops ─────────────────────────────────
  static const String shops = '/shops/index';
  static const String shopStore = '/shops/store';
  static String shop(int id) => '/shops/$id';
  static String shopUpdate(int id) => '/shops/$id/update';
  static String shopDestroy(int id) => '/shops/$id/destroy';

  // ── Products ──────────────────────────────
  static const String products = '/products/index';
  static const String productStore = '/products/store';
  static String product(int id) => '/products/$id';
  static String productUpdate(int id) => '/products/$id/update';
  static String productDestroy(int id) => '/products/$id/destroy';
}
