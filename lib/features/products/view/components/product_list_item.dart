import 'package:flutter/material.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/entry/view/entry_screen.dart';
import 'package:mepov/features/exit/view/exit_screen.dart';
import 'package:mepov/features/products/view/components/product_edit_form.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({
    super.key,
    required this.product,
    required this.index,
  });

  final Product product;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index * 200)),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: child,
        );
      },
      curve: Curves.easeInOut,
      child: Container(
        margin: EdgeInsets.only(top: index > 0 ? 15 : 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.teal.shade200,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomCell(
              title: "Produit",
              value: product.name,
            ),
            CustomCell(
              title: "Description",
              value: product.description.isEmpty ? '???' : product.description,
            ),
            CustomCell(
              title: "Barcode",
              value: product.barcode.isEmpty ? '???' : product.barcode,
            ),
            CustomCell(
              title: "Quantité",
              value: product.quantity.toString(),
            ),
            CustomCell(
              title: "Prix",
              value: Convert.intToCurrency(product.price),
            ),
            CustomCell(
              title: "Date",
              value: Convert.dateToString(product.date),
            ),
            PopupMenuButton(
              itemBuilder: (ctx) {
                return [
                  PopupMenuItem(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => ProductEditForm(product: product),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        Width(),
                        Text("Modifier"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => EntryScreen(product: product),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(Icons.arrow_downward),
                        Width(),
                        Text("Voir les entrées"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => ExitScreen(product: product),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(Icons.arrow_upward),
                        Width(),
                        Text("Voir les sorties"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    child: Row(
                      children: [
                        Icon(Icons.delete),
                        Width(),
                        Text("Supprimer"),
                      ],
                    ),
                  ),
                ];
              },
            )
          ],
        ),
      ),
    );
  }
}
