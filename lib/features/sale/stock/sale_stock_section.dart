import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/_shared/components/custom_circ_bar.dart';
import 'package:mepov/features/_shared/components/custom_error_handling_dialog.dart';
import 'package:mepov/features/_shared/components/height.dart';
import 'package:mepov/features/_shared/components/large_title.dart';
import 'package:mepov/features/_shared/components/text_no_data_found.dart';
import 'package:mepov/features/sale/home/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/cart/presentation/components/cart_form_add.dart';

class SaleStockSection extends StatefulWidget {
  const SaleStockSection({super.key});

  @override
  State<SaleStockSection> createState() => _SaleStockSectionState();
}

class _SaleStockSectionState extends State<SaleStockSection> {
  List<Stock> stocks = [];

  @override
  void initState() {
    context.read<SaleBloc>().add(SaleInitEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LargeTitle(text: "Liste des produits"),
        const Height(value: 15),
        Expanded(
          child: BlocConsumer<SaleBloc, SaleState>(
            builder: (context, state) {
              if (state is SaleLoad) {
                return const CustomCircBar();
              }

              if (state is SaleFetchList) {
                stocks = state.stocks;
              }

              if (state is SaleSearchState) {
                stocks = state.stocks;
              }

              return stocks.isEmpty
                  ? const TextNoDataFound()
                  : ListView.builder(
                      itemCount: stocks.length,
                      itemBuilder: (context, index) {
                        var stock = stocks[index];
                        return Container(
                          margin: EdgeInsets.only(top: (index > 0) ? 10 : 0),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                          child: ListTile(
                            title: Text(
                              stock.name ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.shopping_cart),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return CartFormAdd(
                                      cart: Cart(
                                        id: 0,
                                        name: stock.name,
                                        description: stock.description,
                                        productId: stock.productId,
                                        quantity: stock.quantity,
                                        paymentId: 0,
                                        unitAmount: stock.price!,
                                        discount: 0,
                                        total: 0,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Description: ${stock.description}"),
                                Text("Prix: ${Convert.toCurrency(stock.price!)}"),
                                Text("Quantité: ${stock.quantity}"),
                              ],
                            ),
                          ),
                        );
                      },
                    );
            },
            listener: (context, state) {
              if (state is SaleError) {
                showDialog(context: context, builder: (context) => CustomErrorHandlingDialog(content: state.message));
              }
            },
          ),
        )
      ],
    );
  }
}
