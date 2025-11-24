import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/constantes/convert.dart';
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
  final alertController = TextEditingController();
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
    priceController.text = Convert.intToCurrency(product.price);
    alertController.text = product.alert.toString();
  }

  @override
  void dispose() {
    super.dispose();

    nameController.dispose();
    descController.dispose();
    barcodeController.dispose();
    priceController.dispose();
    alertController.dispose();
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextFormField(
                  controller: nameController,
                  title: 'Titre',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                CustomTextFormField(controller: descController, title: 'Description'),
                Height(),
                CustomTextFormField(controller: barcodeController, title: 'Barcode'),
                Height(),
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
                Height(),
                CustomTextFormField(
                  controller: priceController,
                  title: 'Prix',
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
                Height(),
                BlocConsumer<ProductBloc, ProductState>(
                  listener: (context, state) {
                    if (state is ProductSuccess) {
                      process = false;

                      ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.productUpdated));

                      context.read<ProductBloc>().add(ProductInit());

                      Navigator.pop(context);
                    }
                  },
                  builder: (context, state) {
                    if (state is ProductProcess) {
                      process = true;
                    } else if (state is ProductFail) {
                      process = false;
                    }

                    return FilledButton(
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
                                  ProductUpdate(
                                    product: product.copyWith(
                                      name: name,
                                      description: description,
                                      barcode: barcode,
                                      price: price,
                                      alert: alert,
                                    ),
                                  ),
                                );
                              }
                            },
                      child: Text(process ? AppText.process : AppText.update),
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
