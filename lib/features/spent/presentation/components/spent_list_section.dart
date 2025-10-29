import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/spent/presentation/bloc/spent_bloc.dart';
import 'package:mepov/features/spent/presentation/components/spent_list_item.dart';

class SpentListSection extends StatelessWidget {
  const SpentListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BlocConsumer<SpentBloc, SpentState>(
        builder: (context, state) {
          List<Expense> spends = [];

          if (state is SpentLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SpentDisplayList) {
            spends = state.spends;
          }

          if (state is SpentSearchState) {
            spends = state.spends;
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
