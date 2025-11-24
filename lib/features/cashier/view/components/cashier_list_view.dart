import 'package:flutter/material.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/cashier/view/components/cashier_expense_screen.dart';
import 'package:mepov/features/cashier/view/components/cashier_refund_screen.dart';
import 'package:mepov/features/cashier/view/components/cashier_payment_screen.dart';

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
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.teal.shade100),
          child: Row(
            children: [
              CustomCell(title: "Numero", value: cashier.number),
              CustomCell(title: "Montant", value: Convert.intToCurrency(cashier.payment)),
              CustomCell(title: "Dépense", value: Convert.intToCurrency(cashier.expense)),
              CustomCell(title: "Remboursement", value: Convert.intToCurrency(cashier.refund)),
              CustomCell(title: "Total", value: Convert.intToCurrency(cashier.total)),
              CustomCell(title: "Date", value: Convert.dateToString(cashier.date)),
              PopupMenuButton(
                itemBuilder: (ctx) {
                  return [
                    PopupMenuItem(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => CashierExpenseScreen(cashier: cashier),
                        );
                      },
                      child: Text("Dépense"),
                    ),
                    PopupMenuItem(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => CashierRefundScreen(cashier: cashier),
                        );
                      },
                      child: Text("Remboursement"),
                    ),
                    PopupMenuItem(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => CashierPaymentScreen(cashier: cashier),
                        );
                      },
                      child: Text("Paiement"),
                    ),
                  ];
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
