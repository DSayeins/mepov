import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/_shared/components/height.dart';
import 'package:mepov/features/_shared/components/large_title.dart';
import 'package:mepov/features/_shared/components/medium_title.dart';
import 'package:mepov/features/_shared/components/small_title.dart';
import 'package:mepov/features/stocks/presentation/bloc/stock_bloc.dart';

class StockFormRetrieve extends StatefulWidget {
  const StockFormRetrieve({super.key, required this.stock});

  final Stock stock;

  @override
  State<StockFormRetrieve> createState() => _StockFormRetrieveState();
}

class _StockFormRetrieveState extends State<StockFormRetrieve> {
  final lineHeight = 10.0;
  final formKey = GlobalKey<FormState>();
  final quantityController = TextEditingController();
  final destinationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        LargeTitle(text: "Retrait stock"),
        Height(value: lineHeight),
        MediumTitle(text: "Produit: ${widget.stock.name!}"),
        Height(value: lineHeight),
        SizedBox(
          width: 300,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: quantityController,
                  decoration: customInputDecoration(label: "Quantité"),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Le champs est vide.";
                    }

                    final x = int.parse(value);

                    if (x == 0) {
                      return "doit etre > à 0";
                    }

                    if (x > widget.stock.quantity) {
                      return "doit etre < à la quantité du stock.";
                    }

                    return null;
                  },
                ),
                Height(value: lineHeight),
                TextFormField(
                  controller: destinationController,
                  decoration: customInputDecoration(label: "Destination"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Le champs est vide.";
                    }

                    if (value.length < 3) {
                      return "La valeur est trop petite.";
                    }

                    return null;
                  },
                ),
                Height(value: lineHeight),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          final quantity = int.parse(quantityController.text);
                          final destination = destinationController.text;

                          context.read<StockBloc>().add(StockRetrieveEvent({
                                'quantity': quantity,
                                'destination': destination,
                                'stock': widget.stock,
                              }));

                          Navigator.pop(context);
                        }
                      },
                      child: const Text("Enregistrer"),
                    ),
                  ],
                )
              ],
            ),
          ),
        )
      ],
    );
  }
}
