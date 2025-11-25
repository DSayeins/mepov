import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/movement/view/movement_screen.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/products/view/components/product_edit_form.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({super.key, required this.product, required this.index, required this.user});

  final Product product;
  final int index;
  final User user;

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

    List<PopupMenuItem> menuItems = [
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
            builder: (ctx) => MovementScreen(user: user, product: product),
          );
        },
        child: Row(children: [Icon(FontAwesomeIcons.upDown), Width(), Text("Voir les mouvements")]),
      ),
    ];

    if (user.role == 'admin') {
      menuItems.add(
        PopupMenuItem(
          onTap: user.role != 'admin'
              ? null
              : () {
                  showDialog(
                    context: context,
                    builder: (ctx) => QuestionDialog(
                      question: "Voulez-vous supprimer l'article ${product.name} ?",
                      action: () {
                        context.read<ProductBloc>().add(ProductDelete(id: product.id));
                      },
                    ),
                  );
                },
          child: Row(children: [Icon(Icons.delete), Width(), Text("Supprimer")]),
        ),
      );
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
                return menuItems;
              },
            ),
          ],
        ),
      ),
    );
  }
}
