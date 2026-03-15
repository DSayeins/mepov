import 'package:mepov/cores/helpers/excel_exporter.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/cores/request/transaction_history_request.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY CONTROLLER
//  Gestion de l'historique des transactions
// ─────────────────────────────────────────────

class TransactionHistoryController {
  final _transactionRequest = TransactionHistoryRequest();

  // ───────────────────────────────────────────
  //  RÉCUPÉRATION DES TRANSACTIONS
  // ───────────────────────────────────────────

  /// Retourne toutes les transactions
  Future<List<TransactionHistory>> getAll() async {
    return await _transactionRequest.getAllTransactions();
  }

  /// Retourne une transaction par son ID
  Future<TransactionHistory?> getById(int id) async {
    try {
      return await _transactionRequest.getTransaction(id);
    } catch (_) {
      return null;
    }
  }

  // ───────────────────────────────────────────
  //  FILTRES ET RECHERCHE
  // ───────────────────────────────────────────

  /// Filtre les transactions par type
  Future<List<TransactionHistory>> filterByType(String type) async {
    final transactions = await getAll();
    return transactions
        .where((t) => t.type.toLowerCase() == type.toLowerCase())
        .toList();
  }

  /// Filtre les transactions par date
  Future<List<TransactionHistory>> filterByDate(DateTime date) async {
    final transactions = await getAll();
    return transactions
        .where((t) => _isSameDate(t.date, date))
        .toList();
  }

  /// Filtre les transactions par statut
  Future<List<TransactionHistory>> filterByStatus(String status) async {
    final transactions = await getAll();
    return transactions
        .where((t) => t.status.toLowerCase() == status.toLowerCase())
        .toList();
  }

  /// Recherche les transactions par client
  Future<List<TransactionHistory>> searchByClient(String query) async {
    final transactions = await getAll();
    final searchQuery = query.toLowerCase();
    return transactions
        .where((t) => t.fullname.toLowerCase().contains(searchQuery))
        .toList();
  }

  /// Filtre les transactions entre deux dates
  Future<List<TransactionHistory>> filterByDateRange(DateTime start, DateTime end) async {
    final transactions = await getAll();
    return transactions
        .where((t) => t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  // ───────────────────────────────────────────
  //  STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le nombre total de transactions
  Future<int> getCount() async {
    final transactions = await getAll();
    return transactions.length;
  }

  /// Retourne le total des ventes par statut
  Future<Map<String, int>> getTotalByStatus() async {
    final transactions = await getAll();
    final totals = <String, int>{};

    for (final transaction in transactions) {
      totals[transaction.status] = (totals[transaction.status] ?? 0) + 1;
    }

    return totals;
  }

  /// Retourne le total des ventes par type
  Future<Map<String, int>> getTotalByType() async {
    final transactions = await getAll();
    final totals = <String, int>{};

    for (final transaction in transactions) {
      totals[transaction.type] = (totals[transaction.type] ?? 0) + 1;
    }

    return totals;
  }

  /// Retourne le chiffre d'affaires total
  Future<int> getTotalRevenue() async {
    final transactions = await getAll();
    return transactions.fold<int>(0, (sum, t) => sum + t.net);
  }

  /// Retourne le total des paiements reçus
  Future<int> getTotalPaid() async {
    final transactions = await getAll();
    return transactions.fold<int>(0, (sum, t) => sum + t.paid);
  }

  /// Retourne le total des restes à payer
  Future<int> getTotalRemaining() async {
    final transactions = await getAll();
    return transactions.fold<int>(0, (sum, t) => sum + t.remain);
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  /// Exporte les transactions vers Excel
  Future<String> exportExcel({required List<TransactionHistory> transactions}) async {
    final data = ExcelDataBuilder<TransactionHistory>()
        .withHeaders([
          'ID',
          'Date',
          'Client',
          'Type',
          'Brut',
          'Réduction',
          'Net',
          'Payé',
          'Restant',
          'Statut',
          'Utilisateur',
        ])
        .addFromList(transactions, (t) => [
              t.id,
              t.date,
              t.fullname,
              t.type,
              t.brut,
              t.discount,
              t.net,
              t.paid,
              t.remain,
              t.status,
              t.username ?? '-',
            ])
        .build();

    return await data.export(
      filename: 'Historique_des_transactions',
      sheetName: 'Transactions',
    );
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Vérifie si deux dates sont le même jour
  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
