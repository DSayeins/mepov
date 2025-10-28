import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/_shared/components/custom_text_form_field.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';

class FormEditProductPrice extends StatefulWidget {
  const FormEditProductPrice({super.key, required this.cart});

  final Cart cart;

  @override
  State<FormEditProductPrice> createState() => _FormEditProductPriceState();
}

class _FormEditProductPriceState extends State<FormEditProductPrice> {
  final key = GlobalKey<FormState>();
  final quantityController = TextEditingController(text: '0');
  final discountController = TextEditingController(text: '0');

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
    discountController.dispose();
  }

  @override
  void initState() {
    super.initState();

    quantityController.text = "${widget.cart.quantity}";
    discountController.text = "${widget.cart.discount}";
  }

  @override
  Widget build(BuildContext context) {
    final stock = widget.cart;
    return Form(
      key: key,
      child: SimpleDialog(
        title: Text("Modifier les données de ${stock.name}"),
        contentPadding: const EdgeInsets.all(20),
        children: [
          CustomTextFormField(
            title: "Quantité",
            controller: quantityController,
            validator: (e) {
              if (e!.isEmpty) {
                return AppText.emptyField;
              }

              final integer = int.parse(e);

              if (integer <= 0) {
                return "Cette valeur n'est pas valide.";
              }

              return null;
            },
          ),
          const SizedBox(height: 20),
          CustomTextFormField(
            title: "Réduction",
            controller: discountController,
            validator: (e) {
              if (e!.isEmpty) {
                return AppText.emptyField;
              }

              var x = int.parse(e);

              if (x > widget.cart.total) {
                return "Impossible, diminuer la valeur.";
              }

              return null;
            },
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                final cart = widget.cart;

                final quantity = int.parse(quantityController.text);
                final discount = int.parse(discountController.text);

                context.read<CartBloc>().add(
                      CartUpdateEvent(
                        cart.copyWith(
                          quantity: quantity,
                          discount: discount,
                          total: (cart.unitAmount * quantity) - discount,
                        ),
                      ),
                    );
                Navigator.of(context).pop();
              }
            },
            child: const Text("Modifier"),
          ),
        ],
      ),
    );
  }
}
