import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

class ProductEditForm extends StatefulWidget {
  const ProductEditForm({super.key, required this.product});

  final Product product;

  @override
  State<ProductEditForm> createState() => _ProductEditFormState();
}

class _ProductEditFormState extends State<ProductEditForm> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final barcodeController = TextEditingController();
  final key = GlobalKey<FormState>();

  late Product product;
  bool process = false;

  @override
  void initState() {
    super.initState();

    product = widget.product;

    nameController.text = product.name;
    descController.text = product.description;
    barcodeController.text = product.barcode;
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
    return SimpleDialog(
      title: MediumTitle(text: "Mis à jour produit"),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: key,
            child: Column(
              children: [
                CustomTextFormField(
                  controller: nameController,
                  title: 'Libelle',
                ),
                Height(),
                CustomTextFormField(
                  controller: descController,
                  title: 'Description',
                ),
                Height(),
                CustomTextFormField(
                  controller: barcodeController,
                  title: 'Barcode',
                ),
                Height(),
                BlocConsumer<ProductBloc, ProductState>(
                  listener: (context, state) {
                    if (state is ProductProcess) {
                      process = true;
                    }

                    if (state is ProductSuccess) {
                      process = false;

                      ScaffoldMessenger.of(context).showSnackBar(
                        successSnackbar(message: AppText.productUpdated),
                      );

                      context.read<ProductBloc>().add(ProductInit());

                      Navigator.pop(context);
                    }
                  },
                  builder: (context, state) {
                    return OutlinedButton(
                      onPressed: process
                          ? null
                          : () {
                              if (key.currentState!.validate()) {
                                var name = nameController.text;
                                var description = descController.text;
                                var barcode = barcodeController.text;

                                context.read<ProductBloc>().add(ProductUpdate(
                                        product: product.copyWith(
                                      name: name,
                                      description: description,
                                      barcode: barcode,
                                    )));
                              }
                            },
                      child: Text(process ? AppText.process : AppText.update),
                    );
                  },
                )
              ],
            ),
          ),
        )
      ],
    );
  }
}
