import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/sale.dart';

// ─────────────────────────────────────────────
//  DASHBOARD REQUEST
//  Accès aux données du tableau de bord
// ─────────────────────────────────────────────

class DashboardRequest extends BaseRequest<Sale> {
  DashboardRequest() : super(table: 'sales', fromMap: Sale.fromMap);

  // ───────────────────────────────────────────
  //  GET RECENT SALES (limit 15)
  // ───────────────────────────────────────────

  /// Retourne toutes les ventes du mois en cours (pour les calculs KPIs).
  Future<List<Sale>> getMonthlySales() async {
    final firstDayMs = DateTime(DateTime.now().year, DateTime.now().month, 1).millisecondsSinceEpoch;
    return rawQuery('SELECT * FROM `$table` WHERE `date` >= $firstDayMs ORDER BY id DESC');
  }

  /// Retourne toutes les ventes depuis [from] (pour les statistiques par période).
  Future<List<Sale>> getSalesSince(DateTime from) {
    return rawQuery(
      'SELECT * FROM `$table` WHERE `date` >= ${from.millisecondsSinceEpoch} ORDER BY id DESC',
    );
  }
}
