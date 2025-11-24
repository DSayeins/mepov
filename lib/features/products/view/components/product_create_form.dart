import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/constantes/convert.dart';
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
  final quantityController = TextEditingController();
  final priceController = TextEditingController();
  final alertController = TextEditingController();
  final key = GlobalKey<FormState>();

  bool process = false;

  @override
  void initState() {
    super.initState();

    alertController.text = '0';
  }

  @override
  void dispose() {
    super.dispose();

    nameController.dispose();
    descController.dispose();
    barcodeController.dispose();
    quantityController.dispose();
    priceController.dispose();
    alertController.dispose();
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      return AppText.toShort;
                    }

                    return null;
                  },
                ),
                const Height(),
                CustomTextFormField(title: "Description", controller: descController, maxLines: 3),
                const Height(),
                CustomTextFormField(title: "Code barre", controller: barcodeController),
                const Height(),
                CustomTextFormField(
                  title: "Alerte stock",
                  controller: alertController,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                const Height(),
                CustomTextFormField(
                  title: "Prix",
                  controller: priceController,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intvalue = Convert.toint(value);
                      final currency = Convert.intToCurrency(intvalue);

                      priceController.value = TextEditingValue(
                        text: currency,
                        selection: TextSelection.collapsed(offset: currency.length - 4),
                      );
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value == '0 CFA') {
                      return AppText.equalToZero;
                    }

                    return null;
                  },
                ),
                const Height(),
                BlocConsumer<ProductBloc, ProductState>(
                  listener: (context, state) {
                    if (state is ProductSuccess) {
                      process = false;

                      nameController.clear();
                      descController.clear();
                      barcodeController.clear();
                      priceController.clear();

                      ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.productRegistered));

                      context.read<ProductBloc>().add(ProductInit());
                    }
                  },
                  builder: (context, state) {
                    if (state is ProductProcess) {
                      process = true;
                    } else if (state is ProductSuccess) {
                    } else if (state is ProductFail) {
                      process = false;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (key.currentState!.validate()) {
                                final name = nameController.text;
                                final description = descController.text;
                                final barcode = barcodeController.text;
                                final price = Convert.currencyToInt(priceController.text);
                                final alert = Convert.toint(alertController.text);

                                context.read<ProductBloc>().add(
                                  ProductStore(
                                    data: {
                                      'id': 0,
                                      'name': name,
                                      'description': description,
                                      'barcode': barcode,
                                      'price': price,
                                      'quantity': 0,
                                      'alert': alert,
                                    },
                                  ),
                                );
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: Icon(Icons.save),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
