import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';

class PaymentSaveScreen extends StatefulWidget {
  const PaymentSaveScreen({super.key, required this.amount});

  final int amount;

  @override
  State<PaymentSaveScreen> createState() => _PaymentSaveScreenState();
}

class _PaymentSaveScreenState extends State<PaymentSaveScreen> {
  int get amount => widget.amount;

  final amountController = TextEditingController();
  final discountController = TextEditingController();
  final netController = TextEditingController();

  final formkey = GlobalKey<FormState>();
  final kinds = ['Espèce', 'Nita', 'AmanaTa'];
  String? selectedKind;

  bool process = false;

  @override
  void initState() {
    super.initState();
    amountController.text = Convert.intToCurrency(amount);
    netController.text = Convert.intToCurrency(amount);
    selectedKind = kinds.first;
  }

  @override
  void dispose() {
    super.dispose();
    amountController.dispose();
    discountController.dispose();
    netController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: MediumTitle(text: "Confirmer l'opération"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField(
                  initialValue: selectedKind,
                  decoration: customInputDecoration(label: "Type de paiement"),
                  items: kinds
                      .map((kind) =>
                          DropdownMenuItem(value: kind, child: Text(kind)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedKind = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.required;
                    }
                  },
                ),
                Height(),
                TextFormField(
                  controller: amountController,
                  readOnly: true,
                  decoration: customInputDecoration(label: "Montant brut"),
                ),
                Height(),
                TextFormField(
                  controller: discountController,
                  decoration: customInputDecoration(label: "Réduction"),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intValue = Convert.currencyToInt(value);

                      if (intValue > amount) {
                        discountController.text = "";
                        netController.text = Convert.intToCurrency(amount);

                        showDialog(
                          context: context,
                          builder: (ctx) => ErrorDialog(
                              content:
                                  "Le montant de la remise est supérieur au montant de la vente."),
                        );

                        return;
                      }

                      final netValue = amount - intValue;

                      discountController.value = TextEditingValue(
                        text: Convert.intToCurrency(intValue),
                        selection: TextSelection.collapsed(
                          offset: Convert.intToCurrency(intValue).length - 4,
                        ),
                      );

                      netController.text = Convert.intToCurrency(netValue);
                    } else {
                      netController.text = Convert.intToCurrency(amount);
                    }
                  },
                ),
                Height(),
                TextFormField(
                  controller: netController,
                  readOnly: true,
                  decoration: customInputDecoration(label: "Montant net"),
                ),
                Height(),
                BlocConsumer<PaymentBloc, PaymentState>(
                  listener: (context, state) {
                    if (state is PaymentSuccess) {
                      process = false;
                      context.read<CartBloc>().add(CartEmpty());
                      context.read<SaleProductBloc>().add(SaleProductInit());
                      Navigator.pop(context);
                    }

                    if (state is PaymentFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    if (state is PaymentProcess) {
                      process = true;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final discount = Convert.currencyToInt(
                                    discountController.text);

                                final net =
                                    Convert.currencyToInt(netController.text);

                                context.read<PaymentBloc>().add(PaymentStore({
                                      'amount': amount,
                                      'discount': discount,
                                      'net': net,
                                      'type': selectedKind,
                                    }));
                              }
                            },
                      label: Text(process ? AppText.process : "Enregistrer"),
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
