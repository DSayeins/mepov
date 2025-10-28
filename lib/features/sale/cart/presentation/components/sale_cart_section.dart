import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/_shared/components/bin_button.dart';
import 'package:mepov/features/_shared/components/large_title.dart';
import 'package:mepov/features/_shared/components/text_no_data_found.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/cart/presentation/components/cart_list_item.dart';
import 'package:mepov/features/sale/payment/presentation/bloc/payment_bloc.dart';

class SaleCartSection extends StatelessWidget {
  const SaleCartSection({super.key});

  @override
  Widget build(BuildContext context) {
    List<Cart> carts = [];

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const LargeTitle(text: "Panier"),
                BinButton(
                  action: () {
                    context.read<CartBloc>().add(CartEmptyEvent());
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: BlocConsumer<CartBloc, CartState>(
                builder: (context, state) {
                  if (state is CartUpdated) {
                    carts = state.carts;
                    context.read<PaymentBloc>().add(CalculateAmount(carts));
                  }

                  return carts.isEmpty
                      ? const TextNoDataFound()
                      : ListView.builder(
                          itemCount: carts.length,
                          itemBuilder: (context, index) {
                            var stock = carts[index];
                            return Container(
                              margin: EdgeInsets.only(top: (index > 0) ? 10 : 0),
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                border: Border.fromBorderSide(BorderSide(width: 2)),
                              ),
                              child: SaleCartListItem(cart: stock),
                            );
                          },
                        );
                },
                listener: (context, state) {
                  if (state is CartError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message)),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
