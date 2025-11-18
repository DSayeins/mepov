import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/components/small_title.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cart_item.dart';
import 'package:mepov/cores/models/sale_product.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';

class CartAddForm extends StatefulWidget {
  const CartAddForm({super.key, required this.product});

  final SaleProduct product;

  @override
  State<CartAddForm> createState() => _CartAddFormState();
}

class _CartAddFormState extends State<CartAddForm> {
  SaleProduct get product => widget.product;

  final quantityController = TextEditingController();
  final formkey = GlobalKey<FormState>();

  bool process = false;

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MediumTitle(text: "Ajout au panier"),
          Height(),
          SmallTitle(text: "Produit: ${product.name}")
        ],
      ),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextFormField(
                  controller: quantityController,
                  title: "Quantité",
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value == '0') {
                      return AppText.equalToZero;
                    }

                    return null;
                  },
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intvalue = Convert.toint(value);
                      if (intvalue > product.quantity) {
                        showDialog(
                          context: context,
                          builder: (ctx) => ErrorDialog(
                              content:
                                  "La quantité saisie est supérieur à celle du stock."),
                        );

                        quantityController.text = "${product.quantity}";
                      }
                    }
                  },
                ),
                Height(),
                BlocConsumer<CartBloc, CartState>(
                  listener: (context, state) {
                    if (state is CartProcess) {
                      process = true;
                    }

                    if (state is CartFail) {
                      process = false;
                      Navigator.pop(context);
                    }

                    if (state is CartProvideData) {
                      process = false;
                      Navigator.pop(context);
                    }
                  },
                  builder: (context, state) {
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final quantity =
                                    Convert.toint(quantityController.text);

                                context.read<CartBloc>().add(CartAdd(
                                    CartData.fromMap({
                                      'id': product.id,
                                      'name': product.name,
                                      'description': product.description,
                                      'barcode': product.barcode,
                                      'quantity': quantity,
                                      'price': product.price,
                                      'max': product.quantity,
                                    }),
                                    product.quantity));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.add),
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
