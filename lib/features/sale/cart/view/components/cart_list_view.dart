import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/cart/view/components/cart_edit_form.dart';

class CartListView extends StatelessWidget {
  const CartListView({super.key, required this.carts});

  final List<CartData> carts;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: carts.length,
      itemBuilder: (context, index) {
        final cart = carts[index];

        return Container(
          padding: const EdgeInsets.all(20),
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          decoration: BoxDecoration(border: Border.all()),
          child: Row(
            children: [
              CustomCell(title: "Nom", value: cart.name),
              CustomCell(title: "Description", value: cart.description),
              CustomCell(title: "Quantité", value: "${cart.quantity}"),
              CustomCell(
                  title: "Prix", value: Convert.intToCurrency(cart.price)),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => CartEditForm(cart: cart),
                      );
                    },
                    icon: Icon(
                      Icons.edit,
                      color: Colors.blue,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      context.read<CartBloc>().add(CartDelete(cart));
                    },
                    icon: Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}
