import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/refund/presentation/bloc/refund_bloc.dart';

class RefundCreateForm extends StatefulWidget {
  const RefundCreateForm({super.key});

  @override
  State<RefundCreateForm> createState() => _RefundCreateFormState();
}

class _RefundCreateFormState extends State<RefundCreateForm> {
  final _key = GlobalKey<FormState>();
  final amountController = TextEditingController();
  final quantityController = TextEditingController();
  final discountController = TextEditingController();
  final finalController = TextEditingController();

  Product? _selectedItem;
  int finalAmount = 0;

  @override
  void dispose() {
    super.dispose();
    amountController.dispose();
    quantityController.dispose();
    discountController.dispose();
    finalController.dispose();
  }

  @override
  void initState() {
    super.initState();
  }

  void _calculate() {
    int quantity = 1;
    int discount = 0;
    int price = 0;

    // price = _selectedItem!.price;

    if (quantityController.text.isNotEmpty && quantityController.text != '0') {
      quantity = int.parse(quantityController.text);
    }

    if (discountController.text.isNotEmpty && discountController.text != '0') {
      discount = int.parse(discountController.text);
    }

    setState(() {
      amountController.text = (price * quantity).toString();
      finalController.text = ((price * quantity) - discount).toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RefundBloc, RefundState>(
      builder: (context, state) {
        List<Product> products = [];
        late Cashier register;

        return Form(
          key: _key,
          child: SimpleDialog(
            contentPadding: const EdgeInsets.all(20),
            children: [
              Text(
                "Retour d'article",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 300,
                child: DropdownButtonFormField<Product>(
                  onChanged: (e) {
                    setState(() {
                      _selectedItem = e;
                    });
                    _calculate();
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  validator: (e) {
                    if (e == null) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                  initialValue: _selectedItem,
                  items: products
                      .map((product) => DropdownMenuItem<Product>(
                          value: product,
                          child:
                              Text("${product.name} (${product.description})")))
                      .toList(),
                ),
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                title: "Quantité",
                controller: quantityController,
                onChanged: (e) {
                  _calculate();
                },
                validator: (e) {
                  if (e!.isEmpty) {
                    return AppText.emptyField;
                  }

                  if (e == '0') {
                    return AppText.equalToZero;
                  }

                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                title: "Montant",
                controller: amountController,
                readOnly: true,
                validator: (e) {
                  if (e!.isEmpty) return AppText.emptyField;

                  if (e == '0') return AppText.equalToZero;

                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                title: "Remise",
                controller: discountController,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (e) {
                  _calculate();
                },
                validator: (e) {
                  if (e!.isEmpty) return AppText.emptyField;

                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormField(
                title: "Montant finale",
                controller: finalController,
                readOnly: true,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (e) {
                  if (e!.isEmpty) return AppText.emptyField;

                  if (e == '0') return AppText.equalToZero;

                  final value = int.parse(e);

                  return null;
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                  onPressed: () {
                    if (_key.currentState!.validate()) {
                      var quantity = quantityController.text;
                      var amount = finalController.text;
                      var product = _selectedItem;

                      amountController.clear();
                      quantityController.clear();
                      finalController.clear();
                    }
                  },
                  child: const Text("Enregistrer")),
            ],
          ),
        );
      },
    );
  }
}
