import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/movement/view/movement_screen.dart';
import 'package:mepov/features/products/view/components/product_edit_form.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({super.key, required this.product, required this.index});

  final Product product;
  final int index;

  @override
  Widget build(BuildContext context) {
    Color? color;
    final int marge = product.alert + 10;

    if (product.quantity <= product.alert) {
      color = Colors.red.shade100;
    } else if (product.quantity > product.alert && product.quantity < marge) {
      color = Colors.amber.shade100;
    } else {
      color = Colors.teal.shade100;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index * 200)),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(opacity: value, child: child);
      },
      curve: Curves.easeInOut,
      child: Container(
        margin: EdgeInsets.only(top: index > 0 ? 15 : 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: color),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomCell(title: "Produit", value: product.name),
            CustomCell(title: "Description", value: product.description.isEmpty ? '???' : product.description),
            CustomCell(title: "Barcode", value: product.barcode.isEmpty ? '???' : product.barcode),
            CustomCell(title: "Quantité", value: product.quantity.toString()),
            CustomCell(title: "Prix", value: Convert.intToCurrency(product.price)),
            CustomCell(title: "Date", value: Convert.dateToString(product.date)),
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
                    child: Row(children: [Icon(Icons.edit), Width(), Text("Modifier")]),
                  ),
                  PopupMenuItem(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => MovementScreen(product: product),
                      );
                    },
                    child: Row(children: [Icon(FontAwesomeIcons.upDown), Width(), Text("Voir les mouvements")]),
                  ),

                  PopupMenuItem(child: Row(children: [Icon(Icons.delete), Width(), Text("Supprimer")])),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}
