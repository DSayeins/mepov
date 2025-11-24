import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';

class ExpenseListView extends StatelessWidget {
  const ExpenseListView({super.key, required this.expenses});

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
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.red.shade100),
          child: Row(
            children: [
              CustomCell(title: "Date", value: Convert.dateToString(expense.date)),
              CustomCell(title: "Montant", value: Convert.intToCurrency(expense.amount)),
              CustomCell(title: "Description", value: expense.description),
              IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => QuestionDialog(
                      question: "Voulez-vous supprimer la dépense ${expense.description} du ${expense.date} ?",
                      action: () {
                        context.read<ExpenseBloc>().add(ExpenseDelete(expense.id));
                      },
                    ),
                  );
                },
                icon: Icon(Icons.delete),
              ),
            ],
          ),
        );
      },
    );
  }
}
