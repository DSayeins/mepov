import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/view/components/expense_create_form.dart';
import 'package:mepov/features/expense/view/components/expense_list_view.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List<Expense> expenses = [];

  @override
  void initState() {
    super.initState();

    context.read<ExpenseBloc>().add(ExpenseGetAll());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Background(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LargeTitle(text: "Liste des dépenses"),
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => ExpenseCreateForm(),
                      );
                    },
                    label: Text("Ajouter"),
                    icon: Icon(Icons.add),
                  )
                ],
              ),
            ],
          ),
        ),
        Height(),
        Expanded(
          child: Background(
            child: BlocConsumer<ExpenseBloc, ExpenseState>(
              listener: (context, state) {
                if (state is ExpenseFail) {
                  showDialog(
                    context: context,
                    builder: (ctx) => ErrorDialog(content: state.message),
                  );
                }
              },
              builder: (context, state) {
                if (state is ExpenseLoad) {
                  return CustomCircBar();
                }

                if (state is ExpenseProvideData) {
                  expenses = state.expenses;
                }

                return expenses.isEmpty
                    ? TextNoDataFound()
                    : ExpenseListView(expenses: expenses);
              },
            ),
          ),
        )
      ],
    );
  }
}
