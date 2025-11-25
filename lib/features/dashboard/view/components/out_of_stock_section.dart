import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/row_background.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';

class OutOfStockSection extends StatelessWidget {
  const OutOfStockSection({super.key});

  @override
  Widget build(BuildContext context) {
    List<Product> products = [];

    return Expanded(
      child: Background(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Rupture de stock", style: Theme.of(context).textTheme.headlineSmall),
            const Height(),
            Expanded(
              child: BlocBuilder<DashboardBloc, DashboardState>(
                builder: (context, state) {
                  if (state is DashboardLoadingProducts) {
                    return CustomCircBar();
                  } else if (state is DashboardProvideProducts) {
                    products = state.products;
                    context.read<DashboardBloc>().add(DashboardInitLastSale());
                  }

                  return products.isEmpty
                      ? TextNoDataFound()
                      : ListView.builder(
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final marge = product.alert + 10;

                            Color color = Colors.red.shade100;

                            if (product.quantity > product.alert && product.quantity <= marge) {
                              color = Colors.amber.shade100;
                            }

                            return RowBackground(
                              color: color,
                              margin: index > 0 ? 10 : 0,
                              child: Row(
                                children: [
                                  CustomCell(title: "Nom", value: product.name),
                                  CustomCell(title: "Quantité", value: product.quantity.toString()),
                                ],
                              ),
                            );
                          },
                          itemCount: products.length,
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
