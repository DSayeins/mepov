import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/presentation/components/spent_list_item.dart';

class SpentListSection extends StatelessWidget {
  const SpentListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BlocConsumer<ExpenseBloc, ExpenseState>(
        builder: (context, state) {
          List<Expense> spends = [];

          if (state is ExpenseLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ExpenseDisplayList) {
            spends = state.expenses;
          }

          if (state is ExpenseSearchState) {
            spends = state.expenses;
          }

          return spends.isEmpty
              ? Center(child: Text(AppText.noDataFound))
              : ListView.builder(
                  itemCount: spends.length,
                  itemBuilder: (context, index) {
                    final spent = spends[index];
                    return SpentListItem(
                      spent: spent,
                      index: index,
                    );
                  },
                );
        },
        listener: (context, state) {},
      ),
    );
  }
}
