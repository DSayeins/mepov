import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/cart/view/components/cart_list_view.dart';
import 'package:mepov/features/sale/payment/view/bloc/payment_bloc.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<CartData> carts = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LargeTitle(text: "Panier"),
              IconButton(
                onPressed: () {
                  context.read<CartBloc>().add(CartEmpty());
                },
                icon: Icon(Icons.delete),
              ),
            ],
          ),
          Height(),
          Expanded(
            child: BlocConsumer<CartBloc, CartState>(
              listener: (context, state) {
                if (state is CartFail) {
                  showDialog(
                    context: context,
                    builder: (ctx) => ErrorDialog(content: state.message),
                  );
                }

                if (state is CartProvideData) {
                  context
                      .read<PaymentBloc>()
                      .add(PaymentCalculate(state.carts));
                }
              },
              builder: (context, state) {
                if (state is CartProvideData) {
                  carts = state.carts;
                }

                return carts.isEmpty
                    ? TextNoDataFound()
                    : CartListView(carts: carts);
              },
            ),
          ),
          // Container(
          //   padding: const EdgeInsets.all(20),
          //   decoration: BoxDecoration(
          //     color: Colors.teal,
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.end,
          //     children: [
          //       Text(
          //         "Total: ",
          //         style: TextStyle(color: Colors.white, fontSize: 20),
          //       ),
          //       Text(
          //         Convert.intToCurrency(0),
          //         style: TextStyle(color: Colors.white, fontSize: 20),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
