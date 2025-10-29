import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/_shared/components/custom_text_form_field.dart';
import 'package:mepov/features/bring_back/presentation/bloc/bring_back_bloc.dart';
import 'package:mepov/features/_bloc/bring_back_add/bring_back_add_bloc.dart';

class BringBackAddForm extends StatefulWidget {
  const BringBackAddForm({super.key});

  @override
  State<BringBackAddForm> createState() => _BringBackAddFormState();
}

class _BringBackAddFormState extends State<BringBackAddForm> {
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
    context.read<BringBackAddBloc>().add(BringBackAddInit());
  }

  void _calculate() {
    int quantity = 1;
    int discount = 0;
    int price = 0;

    price = _selectedItem!.price;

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
    return BlocBuilder<BringBackAddBloc, BringBackAddState>(
      builder: (context, state) {
        List<Product> products = [];
        late Cashier register;

        if (state is BringBackAddInitFinished) {
          products = state.products;
          register = state.register;
        }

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
                  value: _selectedItem,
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

                  if (value > register.amount) {
                    return "Cette somme n'est pas dans la caisse.";
                  }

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

                      context.read<BringBackBloc>().add(BringBackAddItemEvent(
                            BringBack(
                              productId: product!.id,
                              description: '',
                              quantity: int.parse(quantity),
                              amount: int.parse(amount),
                              date: DateTime.now(),
                            ),
                          ));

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
