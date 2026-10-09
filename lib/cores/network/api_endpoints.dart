abstract class ApiEndpoints {
  // ── System ────────────────────────────────
  static const String ping = '/ping';

  // ── Sync ──────────────────────────────────
  static const String sync = '/sync';

  // ── Auth ──────────────────────────────────
  static const String login = '/auth/login';

  // ── Transfers ─────────────────────────────
  static const String transferStore = '/transfers/store';
  static const String transferPending = '/transfers/pending';
  static String transferAcknowledge(String id) => '/transfers/$id/acknowledge';
}
