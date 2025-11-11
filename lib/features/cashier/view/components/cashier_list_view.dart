import 'package:flutter/material.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';

class CashierListView extends StatelessWidget {
  const CashierListView({super.key, required this.cashiers});

  final List<Cashier> cashiers;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: cashiers.length,
      itemBuilder: (context, index) {
        final cashier = cashiers[index];

        return Container(
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(border: Border.all()),
          child: Row(
            children: [
              CustomCell(title: "Numero", value: cashier.number),
              CustomCell(
                title: "Montant",
                value: Convert.intToCurrency(cashier.amount),
              ),
              CustomCell(
                title: "Dépense",
                value: Convert.intToCurrency(cashier.expense),
              ),
              CustomCell(
                title: "Date",
                value: Convert.dateToString(cashier.date),
              ),
              FilledButton(
                onPressed: () {},
                child: Text("voir les détails"),
              )
            ],
          ),
        );
      },
    );
  }
}
