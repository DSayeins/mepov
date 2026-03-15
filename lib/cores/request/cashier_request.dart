import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';

class CashierRequest extends BaseRequest<Cashier> {
  CashierRequest() : super(table: 'cashiers', fromMap: Cashier.fromMap);

  // ─────────────────────────────────────────────
  //  GET LAST — avec création auto si table vide
  // ─────────────────────────────────────────────

  Future<Cashier> getLastOrCreate() async {
    final last = await getLast();
    if (last != null) return last;

    // Première utilisation : création de la caisse initiale
    final id = await store(
      Cashier(
        id: 0,
        number: 'CASH-1',
        date: Convert.dateTimeToDate(DateTime.now()),
        payment: 0,
        expense: 0,
        refund: 0,
        total: 0,
      ).toMap(),
    );

    return getOne(id);
  }

  // ─────────────────────────────────────────────
  //  FILTER BY DATE
  // ─────────────────────────────────────────────

  Future<List<Cashier>> filterByDate(DateTime start, DateTime end) async {
    return getAll(
      where: {
        'date': ['between', start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      },
      order: 'id ASC',
    );
  }

  // ─────────────────────────────────────────────
  //  GET ALL DETAIL (export)
  // ─────────────────────────────────────────────

  Future<List<DetailDataToExport>> getAllDetail({DateTime? start, DateTime? end}) async {
    final conditions = <String>[];

    if (start != null) conditions.add('sales.date >= ${start.millisecondsSinceEpoch}');
    if (end != null) conditions.add('sales.date <= ${end.millisecondsSinceEpoch}');

    final where = conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    return rawQueryAs(
      'SELECT products.name as product, '
      'SUM(sale_items.quantity) as quantity, '
      'SUM(products.price * sale_items.quantity - sale_items.discount) as amount '
      'FROM sale_items '
      'INNER JOIN products ON products.id = sale_items.productId '
      'INNER JOIN sales ON sales.id = sale_items.saleId '
      '$where '
      'GROUP BY products.name '
      'ORDER BY product ASC',
      DetailDataToExport.fromMap,
    );
  }

  // ─────────────────────────────────────────────
  //  OPENING / CLOSING
  // ─────────────────────────────────────────────

  Future<void> setOpeningBalance(int cashierId, int amount) {
    return rawExecute(
      'UPDATE cashiers SET openingBalance = $amount, openingBalanceSet = 1 WHERE id = $cashierId',
    );
  }

  Future<void> closeCashier(int cashierId, int physicalCount) {
    return rawExecute(
      'UPDATE cashiers SET closingBalance = $physicalCount WHERE id = $cashierId',
    );
  }

  // ─────────────────────────────────────────────
  //  CREATE NEXT
  //  Crée la session du jour en incrémentant le
  //  numéro de la dernière caisse.
  // ─────────────────────────────────────────────

  Future<void> createNext(Cashier last, DateTime date) async {
    final parts = last.number.split('-');
    final newNumber = '${parts[0]}-${Convert.toint(parts[1]) + 1}';

    await store(Cashier(id: 0, number: newNumber, date: date, payment: 0, expense: 0, refund: 0, total: 0).toMap());
  }

}
