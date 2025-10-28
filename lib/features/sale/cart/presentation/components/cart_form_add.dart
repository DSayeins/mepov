import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cart.dart';
import 'package:mepov/features/_shared/components/height.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';

class CartFormAdd extends StatefulWidget {
  const CartFormAdd({
    super.key,
    required this.cart,
  });

  final Cart cart;

  @override
  State<CartFormAdd> createState() => _CartFormAddState();
}

class _CartFormAddState extends State<CartFormAdd> {
  final key = GlobalKey<FormState>();
  final controller = TextEditingController(text: "");

  @override
  void dispose() {
    super.dispose();
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: key,
      child: SimpleDialog(
        contentPadding: const EdgeInsets.all(20),
        children: [
          Text(
            "${widget.cart.name!} - ${widget.cart.description!}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Height(value: 10),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: customInputDecoration(label: "Quantité"),
            validator: (e) {
              if (e != null) {
                if (e.isEmpty) {
                  return AppText.emptyField;
                }

                var value = int.parse(e);

                if (value == 0) {
                  return "La valeur doit etre > 0";
                }

                if (value > widget.cart.quantity) {
                  return "La valeur saisie est trop grande.";
                }
              }

              return null;
            },
          ),
          const Height(value: 15),
          OutlinedButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                var quantity = int.parse(controller.text);
                var cart = widget.cart;
                context.read<CartBloc>().add(
                      CartAddItemEvent(
                        cart.copyWith(
                          quantity: quantity,
                          paymentId: 0,
                          discount: 0,
                          total: (cart.unitAmount * quantity),
                        ),
                      ),
                    );

                Navigator.of(context).pop();
              }
            },
            child: const Text("Ajouter"),
          ),
        ],
      ),
    );
  }
}
