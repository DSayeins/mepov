import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';

class CashRegisterSpentSection extends StatelessWidget {
  const CashRegisterSpentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          border: Border.fromBorderSide(BorderSide()),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Dépenses",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: BlocBuilder<CashRegisterBloc, CashRegisterState>(
                builder: (context, state) {
                  List<Expense> spends = [];

                  if (state is CashRegisterLoad) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is CashRegisterGetSpendsAndPaymentState) {
                    spends = state.spends;
                  }

                  return spends.isEmpty
                      ? Center(child: Text(AppText.noDataFound))
                      : ListView.builder(
                          itemCount: spends.length,
                          itemBuilder: (context, index) {
                            final spent = spends[index];

                            return Container(
                              margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                              decoration: const BoxDecoration(
                                border:
                                    Border.fromBorderSide(BorderSide(width: 2)),
                              ),
                              child: ListTile(
                                title: Text(spent.description),
                                subtitle:
                                    Text(Convert.toCurrency(spent.amount)),
                              ),
                            );
                          },
                        );
                },
              ),
            ),
          ],
        ));
  }
}
