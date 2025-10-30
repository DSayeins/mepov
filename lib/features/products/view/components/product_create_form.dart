import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

class ProductCreateForm extends StatefulWidget {
  const ProductCreateForm({super.key});

  @override
  State<ProductCreateForm> createState() => _ProductCreateFormState();
}

class _ProductCreateFormState extends State<ProductCreateForm> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final barcodeController = TextEditingController();
  final key = GlobalKey<FormState>();

  bool process = false;

  @override
  void dispose() {
    super.dispose();

    nameController.dispose();
    descController.dispose();
    barcodeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      title: MediumTitle(text: "Nouveau produit"),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: key,
            child: Column(
              children: [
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
                const Height(),
                CustomTextFormField(
                  title: "Description",
                  controller: descController,
                ),
                const Height(),
                CustomTextFormField(
                  title: "Code barre",
                  controller: barcodeController,
                ),
                const Height(),
                BlocConsumer<ProductBloc, ProductState>(
                  listener: (context, state) {
                    if (state is ProductProcess) {
                      process = true;
                    }

                    if (state is ProductSuccess) {
                      process = false;

                      nameController.clear();
                      descController.clear();
                      barcodeController.clear();

                      ScaffoldMessenger.of(context).showSnackBar(
                        successSnackbar(message: AppText.productRegistered),
                      );

                      context.read<ProductBloc>().add(ProductInit());
                    }

                    if (state is ProductFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (key.currentState!.validate()) {
                                var name = nameController.text;
                                var description = descController.text;
                                var barcode = barcodeController.text;

                                context
                                    .read<ProductBloc>()
                                    .add(ProductStore(data: {
                                      'id': 0,
                                      'name': name,
                                      'description': description,
                                      'barcode': barcode,
                                    }));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: Icon(Icons.save),
                    );
                  },
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}
