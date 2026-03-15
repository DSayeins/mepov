import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/request/cashier_request.dart';

class AppController {
  final _cashierRequest = CashierRequest();

  /// Initialise la session du jour et retourne la caisse active.
  /// Si la caisse vient d'être créée (nouveau jour), [Cashier.needsOpeningBalance] sera true.
  Future<Cashier> setCashier() async {
    final cashier = await _cashierRequest.getLastOrCreate();
    final nowDate = Convert.dateTimeToDate(DateTime.now());
    final lastDate = Convert.dateTimeToDate(cashier.date);

    if (nowDate.isAfter(lastDate)) {
      await _cashierRequest.createNext(cashier, nowDate);
      return (await _cashierRequest.getLast())!;
    }

    return cashier;
  }
}
