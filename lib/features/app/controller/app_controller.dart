import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/request/cashier_request.dart';

class AppController {
  Future<void> setCashier() async {
    Cashier? cashier = await CashierRequest.getLast();

    if (cashier == null) {
      final id = await CashierRequest.store(
        Cashier(
          id: 0,
          number: 'CASH-1',
          date: DateTime.now(),
          amount: 0,
          expense: 0,
        ),
      );

      cashier = await CashierRequest.getOne(id);
    } else {
      final cashierDate = Convert.dateTimeToDate(cashier.date);
      final nowDate = Convert.dateTimeToDate(DateTime.now());

      if (nowDate.isAfter(cashierDate)) {
        var numberTab = cashier.number.split('-');
        var number = Convert.toint(numberTab[1]);
        var newNumber = "${numberTab[0]}-${number + 1}";

        await CashierRequest.store(
          Cashier(
            id: 0,
            number: newNumber,
            date: nowDate,
            amount: 0,
            expense: 0,
          ),
        );
      }
    }
  }
}
