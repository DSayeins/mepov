import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';

class ExpenseListView extends StatelessWidget {
  const ExpenseListView({
    super.key,
    required this.expenses,
  });

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];

        return Container(
          padding: const EdgeInsets.all(12),
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          decoration: BoxDecoration(border: Border.all()),
          child: Row(
            children: [
              CustomCell(title: "Description", value: expense.description),
              CustomCell(
                  title: "Montant",
                  value: Convert.intToCurrency(expense.amount)),
              CustomCell(
                  title: "Date", value: Convert.dateToString(expense.date)),
              PopupMenuButton(itemBuilder: (context) {
                return [
                  PopupMenuItem(
                      onTap: () {
                        // showDialog(
                        //   context: context,
                        //   builder: (ctx) => ExpenseEditForm(expense: expense),
                        // );
                      },
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          Width(),
                          Text("Modifier"),
                        ],
                      )),
                  PopupMenuItem(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => QuestionDialog(
                            question:
                                "Voulez-vous supprimer la dépense ${expense.description} du ${expense.date} ?",
                            action: () {
                              context
                                  .read<ExpenseBloc>()
                                  .add(ExpenseDelete(expense.id));
                            },
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Icon(Icons.delete),
                          Width(),
                          Text("Supprimer"),
                        ],
                      )),
                ];
              }),
            ],
          ),
        );
      },
    );
  }
}
