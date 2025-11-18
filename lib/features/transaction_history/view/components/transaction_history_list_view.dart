import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/payment/view/payment_screen.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';

class TransactionHistoryListView extends StatefulWidget {
  const TransactionHistoryListView({super.key});

  @override
  State<TransactionHistoryListView> createState() =>
      _TransactionHistoryListViewState();
}

class _TransactionHistoryListViewState
    extends State<TransactionHistoryListView> {
  List<TransactionHistory> transactions = [];

  @override
  void initState() {
    super.initState();
    context.read<TransactionHistoryBloc>().add(TransactionHistoryGetAll());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransactionHistoryBloc, TransactionHistoryState>(
      listener: (context, state) {},
      builder: (context, state) {
        if (state is TransactionHistoryLoad) {
          return CustomCircBar();
        } else if (state is TransactionHistoryProvide) {
          transactions = state.transactions;
        }

        return transactions.isEmpty
            ? TextNoDataFound()
            : ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];

                  Color? color;

                  if (transaction.type == 'crédit') {
                    color = Colors.amber.shade200;
                  } else if (transaction.type == 'vente') {
                    color = Colors.teal.shade200;
                  } else if (transaction.type == 'remboursement') {
                    color = Colors.blue.shade200;
                  } else {
                    color = Colors.red.shade200;
                  }

                  return Container(
                    margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: color,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CustomCell(
                          title: "Date",
                          value: Convert.dateToString(transaction.date),
                        ),
                        CustomCell(
                          title: "Client",
                          value: transaction.fullname,
                        ),
                        CustomCell(
                          title: "Type",
                          value: transaction.type,
                        ),
                        CustomCell(
                          title: "Brut",
                          value: Convert.intToCurrency(transaction.brut),
                        ),
                        CustomCell(
                          title: "Réduction",
                          value: Convert.intToCurrency(transaction.discount),
                        ),
                        CustomCell(
                          title: "Net",
                          value: Convert.intToCurrency(transaction.net),
                        ),
                        SizedBox(
                          width: 80,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Statut"),
                              Badge(
                                padding: EdgeInsets.only(
                                    bottom: 3, left: 5, right: 5),
                                backgroundColor:
                                    transaction.status == 'payer' ||
                                            transaction.status == 'valider'
                                        ? Colors.green
                                        : Colors.red,
                                label: Text(transaction.status),
                              )
                            ],
                          ),
                        ),
                        PopupMenuButton(
                          itemBuilder: (context) {
                            return [
                              PopupMenuItem(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) =>
                                        PaymentScreen(transaction: transaction),
                                  );
                                },
                                child: Text("Paiements"),
                              )
                            ];
                          },
                        )
                      ],
                    ),
                  );
                },
              );
      },
    );
  }
}
