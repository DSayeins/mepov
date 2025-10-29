import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

class ProductEditScreen extends StatefulWidget {
  const ProductEditScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final barcodeController = TextEditingController();
  final key = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    nameController.text = widget.product.name;
    descController.text = widget.product.description ?? "";
    priceController.text = widget.product.price.toString();
    barcodeController.text = widget.product.barcode.toString();
  }

  @override
  void dispose() {
    super.dispose();

    nameController.dispose();
    descController.dispose();
    priceController.dispose();
    barcodeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: key,
      child: SimpleDialog(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        children: [
          Text(
            "Modification",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          CustomTextFormField(
            controller: nameController,
            title: 'Titre',
          ),
          const SizedBox(height: 15),
          CustomTextFormField(
            controller: descController,
            title: 'Description',
          ),
          const SizedBox(height: 15),
          CustomTextFormField(
            controller: priceController,
            title: 'Montant',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
          const SizedBox(height: 15),
          CustomTextFormField(
            controller: barcodeController,
            title: 'Barcode',
          ),
          const SizedBox(height: 15),
          OutlinedButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                var id = widget.product.id;
                var name = nameController.text;
                var description = descController.text;
                var price = int.parse(priceController.text);
                var barcode = barcodeController.text;

                var product = Product(
                  id: id,
                  name: name,
                  description: description,
                  barcode: barcode,
                  price: price,
                );

                context
                    .read<ProductBloc>()
                    .add(ProductEditing(product: product));

                Navigator.pop(context);
              }
            },
            child: const Text("Enregister"),
          ),
        ],
      ),
    );
  }
}
