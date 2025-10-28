import 'package:flutter/material.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/presentation/components/product_edit_screen.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({super.key, required this.product, required this.index});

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
          title: Text("$index - ${product.name} (${product.description})"),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context_) {
                      return ProductEditScreen(
                        product: product,
                      );
                    },
                  );
                },
              ),
            ],
          ),
          subtitle: Text(
            Convert.toCurrency(product.price),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
