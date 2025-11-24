import 'package:flutter/material.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/row_background.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/sale/cart/view/components/cart_add_form.dart';

class SaleProductListView extends StatelessWidget {
  const SaleProductListView({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final enabled = product.quantity > 0;
        final marge = product.alert + 10;

        Color color = Colors.teal.shade100;

        if (product.quantity < product.alert) {
          color = Colors.red.shade100;
        } else if (product.quantity > product.alert && product.quantity <= marge) {
          color = Colors.amber.shade100;
        }

        return RowBackground(
          color: color,
          margin: index > 0 ? 10 : 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomCell(title: "Nom", value: product.name),
              CustomCell(title: "Description", value: product.description),
              CustomCell(title: "Barcode", value: product.barcode),
              CustomCell(title: "Quantité", value: "${product.quantity}"),
              CustomCell(title: "Prix", value: Convert.intToCurrency(product.price)),
              IconButton(
                onPressed: !enabled
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (ctx) => CartAddForm(product: product),
                        );
                      },
                icon: Icon(Icons.add),
              ),
            ],
          ),
        );
      },
    );
  }
}
