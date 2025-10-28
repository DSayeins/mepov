import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/_shared/components/height.dart';
import 'package:mepov/features/_shared/components/medium_title.dart';
import 'package:mepov/features/stocks/presentation/bloc/stock_bloc.dart';

class StockFormAdd extends StatefulWidget {
  const StockFormAdd({super.key, required this.stock});

  final Stock stock;

  @override
  State<StockFormAdd> createState() => _StockFormAddState();
}

class _StockFormAddState extends State<StockFormAdd> {
  final key_ = GlobalKey<FormState>();
  final quantityController = TextEditingController(text: '0');
  final originController = TextEditingController();
  final lineHeight = 10.0;

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: key_,
      child: SimpleDialog(
        contentPadding: const EdgeInsets.all(20),
        children: [
          MediumTitle(text: "Ajout de stock"),
          Height(value: lineHeight),
          TextFormField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            validator: (e) {
              if (e!.isEmpty) {
                return AppText.emptyField;
              }

              if (int.parse(e) == 0) {
                return AppText.equalToZero;
              }

              return null;
            },
            decoration: InputDecoration(
              labelText: "Quantité",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Height(value: lineHeight),
          TextFormField(
            controller: originController,
            decoration: customInputDecoration(label: "Origine"),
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
          OutlinedButton(
            onPressed: () {
              if (key_.currentState!.validate()) {
                final quantity = int.parse(quantityController.text);
                final origin = originController.text;

                context.read<StockBloc>().add(
                      StockStoreEvent({
                        'stock': Stock(
                          id: widget.stock.id,
                          productId: widget.stock.productId,
                          quantity: widget.stock.quantity + quantity,
                        ),
                        'quantity': quantity,
                        'origin': origin,
                      }),
                    );

                Navigator.pop(context);
              }
            },
            child: Text(AppText.save),
          ),
        ],
      ),
    );
  }
}
