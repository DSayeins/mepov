abstract class ApiEndpoints {
  // ── Auth ──────────────────────────────────
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // ── Shops ─────────────────────────────────
  static const String shops = '/shops/all';
  static const String shopStore = '/shops/store';
  static String shop(int id) => '/shops/$id';
  static String shopUpdate(int id) => '/shops/$id/update';
  static String shopDestroy(int id) => '/shops/$id/destroy';

  // ── Sales ─────────────────────────────────
  static const String sales             = '/sales/all';
  static String saleItems(int saleId)   => '/sales/$saleId/items/all';
  static const String saleStore         = '/sales/store';

  // ── Credits ───────────────────────────────
  static const String credits                        = '/credits/all';
  static String creditsForClient(int clientId)       => '/credits/client/$clientId/all';

  // ── Expenses ──────────────────────────────
  static const String expenses            = '/expenses/all';
  static const String expenseStore        = '/expenses/store';
  static String expenseUpdate(int id)     => '/expenses/$id/update';
  static String expenseDestroy(int id)    => '/expenses/$id/destroy';

  // ── Dashboard ─────────────────────────────
  static const String dashboard = '/dashboard';

  // ── Payments ──────────────────────────────
  static const String paymentStore = '/payments/store';

  // ── Movements ─────────────────────────────
  static String movementsByProduct(int productId) => '/products/$productId/movements/all';
  static String movementStore(int productId) => '/products/$productId/movements/store';
  static String movementUpdate(int id) => '/movements/$id/update';

  // ── Clients ───────────────────────────────
  static const String clients              = '/clients/all';
  static const String clientStore          = '/clients/store';
  static String clientUpdate(int id)       => '/clients/$id/update';
  static String clientDestroy(int id)      => '/clients/$id/destroy';

  // ── Products ──────────────────────────────
  static const String products = '/products/all';
  static const String productStore = '/products/store';
  static String product(int id) => '/products/$id';
  static String productUpdate(int id) => '/products/$id/update';
  static String productDestroy(int id) => '/products/$id/destroy';
}
