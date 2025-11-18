import 'package:flutter/material.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/sale_product.dart';
import 'package:mepov/features/sale/cart/view/components/cart_add_form.dart';

class SaleProductListView extends StatelessWidget {
  const SaleProductListView({super.key, required this.products});

  final List<SaleProduct> products;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final enabled = product.quantity > 0;

        return Container(
          padding: const EdgeInsets.all(10),
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          decoration: BoxDecoration(border: Border.all()),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomCell(title: "Nom", value: product.name),
              CustomCell(title: "Description", value: product.description),
              CustomCell(title: "Barcode", value: product.barcode),
              CustomCell(title: "Quantité", value: "${product.quantity}"),
              CustomCell(
                  title: "Prix", value: Convert.intToCurrency(product.price)),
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
              )
            ],
          ),
        );
      },
    );
  }
}
