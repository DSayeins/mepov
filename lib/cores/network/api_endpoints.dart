abstract class ApiEndpoints {
  // ── System ────────────────────────────────
  static const String ping = '/ping';

  // ── Sync ──────────────────────────────────
  static const String sync = '/sync';

  // ── Auth ──────────────────────────────────
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // ── Sales ─────────────────────────────────
  static const String saleStore = '/sales/store';

  // ── Expenses ──────────────────────────────
  static const String expenseStore = '/expenses/store';
  static String expenseUpdate(String id) => '/expenses/$id/update';
  static String expenseDestroy(String id) => '/expenses/$id/destroy';

  // ── Dashboard ─────────────────────────────
  static const String dashboard = '/dashboard';

  // ── Payments ──────────────────────────────
  static const String paymentStore = '/payments/store';

  // ── Movements ─────────────────────────────
  static String movementStore(String productId) => '/products/$productId/movements/store';
  static String movementUpdate(String id) => '/movements/$id/update';

  // ── Clients ───────────────────────────────
  static const String clientStore = '/clients/store';
  static String clientUpdate(String id) => '/clients/$id/update';
  static String clientDestroy(String id) => '/clients/$id/destroy';

  // ── Products ──────────────────────────────
  static const String productStore = '/products/store';
  static String product(String id) => '/products/$id';
  static String productUpdate(String id) => '/products/$id/update';
  static String productDestroy(String id) => '/products/$id/destroy';

  // ── Transfers ─────────────────────────────
  static const String transferStore = '/transfers/store';
  static const String transferPending = '/transfers/pending';
  static String transferAcknowledge(String id) => '/transfers/$id/acknowledge';
}
