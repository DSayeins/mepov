import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/_shared/components/custom_warning_dialog.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/cart/presentation/components/form_edit_product_price.dart';

class SaleCartListItem extends StatelessWidget {
  const SaleCartListItem({super.key, required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text("${cart.name}", style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Description: ${cart.description}"),
          Text("Quantité: ${cart.quantity}"),
          Text("Prix unitaire: ${Convert.toCurrency(cart.unitAmount)}"),
          Text("Réduction: ${Convert.toCurrency(cart.discount)}"),
          Text("Montant total: ${Convert.toCurrency(cart.total)}"),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (context) {
                    return FormEditProductPrice(cart: cart);
                  });
            },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (context) {
                    return CustomWarningDialog(
                      contentName: cart.name!,
                      action: () {
                        context.read<CartBloc>().add(CartRemoveEvent(cart.productId));
                        Navigator.of(context).pop();
                      },
                    );
                  });
            },
            icon: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}
