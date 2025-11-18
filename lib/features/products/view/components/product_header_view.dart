import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/features/products/view/components/product_create_form.dart';

class ProductHeaderView extends StatelessWidget {
  const ProductHeaderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Background(
      child: Row(
        children: [
          const LargeTitle(text: "Liste des produits"),
          Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const ProductCreateForm(),
                  );
                },
                label: Text('Ajouter'),
                icon: Icon(Icons.add),
              ),
              Width(),
              OutlinedButton.icon(
                onPressed: null,
                label: Text('Export excel'),
                icon: Icon(FontAwesomeIcons.fileExcel),
              ),
            ],
          )
        ],
      ),
    );
  }
}
