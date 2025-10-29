import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';

class CashierCartList extends StatelessWidget {
  const CashierCartList({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        Text(
          "Historique",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 10),
        BlocConsumer<CartBloc, CartState>(
          builder: (context, state) {
            List<Cart> carts = [];
            int total = 0;

            if (state is CartLoaded) {
              return const CustomCircBar();
            }

            if (state is CartListFetched) {
              carts = state.carts;
              total = state.total;
            }

            return SizedBox(
              width: 300,
              height: 200,
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.en,
                children: [
                  Expanded(
                    child: carts.isEmpty
                        ? const TextNoDataFound()
                        : ListView.builder(
                            itemCount: carts.length,
                            itemBuilder: (context, index) {
                              var cart = carts[index];

                              return ListTile(
                                title: Text(
                                  cart.name!,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        "Montant unitaire: ${formatter.format(cart.unitAmount)}"),
                                    Text("Quantité: ${cart.quantity}"),
                                    Text(
                                        "Montant brut: ${formatter.format((cart.unitAmount * cart.quantity))}"),
                                    Text(
                                        "Réduction: ${formatter.format(cart.discount)}"),
                                    Text(
                                        "Montant total: ${formatter.format(cart.total)}"),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text("Total: ${formatter.format(total)}"),
                    ],
                  ),
                ],
              ),
            );
          },
          listener: (context, state) {
            if (state is CartError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  backgroundColor: Colors.red, content: Text(state.message)));
              Navigator.of(context).pop();
            }
          },
        )
      ],
    );
  }
}
