import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';

class SpentListItem extends StatelessWidget {
  const SpentListItem({super.key, required this.spent, required this.index});

  final Expense spent;
  final int index;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.simpleCurrency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return Container(
      margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
      decoration: const BoxDecoration(
        border: Border.fromBorderSide(BorderSide()),
      ),
      child: ListTile(
        title: Text(
          spent.description,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("${formatter.format(spent.amount)} | ${spent.date}"),
        trailing: IconButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) {
                return SimpleDialog(
                  contentPadding: const EdgeInsets.all(20),
                  children: [
                    Text(
                        "Voulez-vous supprimer l'enregistrement ${index + 1} ?"),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            context
                                .read<ExpenseBloc>()
                                .add(ExpenseDeleteEvent(spent.id!));

                            Navigator.of(context).pop();
                          },
                          child: const Text("OUI"),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text("NON"),
                        )
                      ],
                    )
                  ],
                );
              },
            );
          },
          icon: const Icon(
            Icons.delete,
            color: Colors.red,
          ),
        ),
      ),
    );
  }
}
