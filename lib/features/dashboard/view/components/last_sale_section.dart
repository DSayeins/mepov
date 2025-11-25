import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/row_background.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';

class LastSaleSection extends StatelessWidget {
  const LastSaleSection({super.key});

  @override
  Widget build(BuildContext context) {
    List<Sale> sales = [];

    return Expanded(
      child: Background(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Les dernières vente", style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Expanded(
              child: BlocBuilder<DashboardBloc, DashboardState>(
                builder: (context, state) {
                  if (state is DashboardLoadingLastSale) {
                    return CustomCircBar();
                  } else if (state is DashboardProvideLastSale) {
                    sales = state.sales;
                  }

                  return sales.isEmpty
                      ? TextNoDataFound()
                      : ListView.builder(
                          itemBuilder: (context, index) {
                            final sale = sales[index];

                            return RowBackground(
                              margin: index > 0 ? 10 : 0,
                              color: Colors.teal.shade100,
                              child: Row(
                                children: [
                                  CustomCell(title: "Type", value: sale.type),
                                  CustomCell(title: "Montant", value: Convert.intToCurrency(sale.net)),
                                  CustomCell(title: "Date", value: Convert.dateToString(sale.date)),
                                ],
                              ),
                            );
                          },
                          itemCount: sales.length,
                        );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
