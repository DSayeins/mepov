import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/_shared/components/custom_text_form_field.dart';
import 'package:mepov/features/products/presentation/bloc/product_bloc.dart';

class ProductAddScreen extends StatefulWidget {
  const ProductAddScreen({super.key});

  @override
  State<ProductAddScreen> createState() => _ProductAddScreenState();
}

class _ProductAddScreenState extends State<ProductAddScreen> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController(text: '0');
  final barcodeController = TextEditingController();
  final key = GlobalKey<FormState>();

  @override
  void dispose() {
    // TODO: implement dispose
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
        contentPadding: const EdgeInsets.all(20),
        children: [
          Text(
            "Ajout de produit",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          CustomTextFormField(
            title: "Titre",
            controller: nameController,
            capitalization: true,
            validator: (e) {
              if (e!.isEmpty) {
                return AppText.emptyField;
              }

              if (e.length < 3) {
                return AppText.shortWord;
              }

              return null;
            },
          ),
          const SizedBox(height: 15),
          CustomTextFormField(
            title: "Description",
            controller: descController,
          ),
          const SizedBox(height: 15),
          CustomTextFormField(
            title: "Montant",
            controller: priceController,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            keyboardType: TextInputType.number,
            validator: (e) {
              if (e!.isEmpty) {
                return AppText.emptyField;
              }

              if (e == '0') {
                return AppText.equalToZero;
              }

              return null;
            },
          ),
          const SizedBox(height: 15),
          CustomTextFormField(
            title: "Code barre",
            controller: barcodeController,
          ),
          const SizedBox(height: 15),
          OutlinedButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                var name = nameController.text;
                var description = descController.text;
                var barcode = barcodeController.text;
                var price = int.parse(priceController.text);

                context.read<ProductBloc>().add(
                      ProductAdding(
                        product: Product(
                          id: 0,
                          name: name,
                          description: description,
                          barcode: barcode,
                          price: price,
                        ),
                      ),
                    );

                nameController.clear();
                descController.clear();
                priceController.clear();
                barcodeController.clear();
              }
            },
            child: Text(AppText.save),
          ),
        ],
      ),
    );
  }
}
