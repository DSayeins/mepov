import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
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
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          border: Border.all(width: 2),
        ),
        child: ListTile(
          title: Text(
            product.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle:
              Text(product.description.isEmpty ? '???' : product.description),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context_) {
                      return ProductEditForm(
                        product: product,
                      );
                    },
                  );
                },
              ),
              IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => QuestionDialog(
                      question:
                          "Voulez-vous supprimer le produit (${product.name}) ?",
                      action: () {
                        context
                            .read<ProductBloc>()
                            .add(ProductDelete(id: product.id));

                        Navigator.pop(ctx);
                      },
                    ),
                  );
                },
                icon: Icon(
                  Icons.delete,
                  color: Colors.red,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
