import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/small_title.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock/presentation/bloc/stock_bloc.dart';

class StockRetrieveForm extends StatefulWidget {
  const StockRetrieveForm({super.key, required this.stock});

  final StockData stock;

  @override
  State<StockRetrieveForm> createState() => _StockRetrieveFormState();
}

class _StockRetrieveFormState extends State<StockRetrieveForm> {
  final formKey = GlobalKey<FormState>();
  final quantityController = TextEditingController();
  final destinationController = TextEditingController();

  StockData get stockData => widget.stock;

  bool process = false;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      title: const LargeTitle(text: "Retrait stock"),
      children: [
        SmallTitle(text: stockData.name),
        Height(),
        SizedBox(
          width: 300,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: quantityController,
                  decoration: customInputDecoration(label: "Quantité"),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    final x = int.parse(value);

                    if (x == 0) {
                      return AppText.equalToZero;
                    }

                    if (x > widget.stock.quantity) {
                      return "doit etre < à la quantité du stock.";
                    }

                    return null;
                  },
                ),
                Height(),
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
                Height(),
                BlocConsumer<StockBloc, StockState>(
                  listener: (context, state) {
                    if (state is StockSuccess) {
                      process = false;
                      context.read<StockBloc>().add(StockGetList());
                      Navigator.pop(context);
                    } else if (state is StockProcess) {
                      process = true;
                    } else if (state is StockError) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formKey.currentState!.validate()) {
                                final quantity =
                                    int.parse(quantityController.text);
                                final destination = destinationController.text;

                                context
                                    .read<StockBloc>()
                                    .add(StockRetrieve(stockData, {
                                      'quantity': quantity,
                                      'destination': destination,
                                    }));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: const Icon(Icons.save),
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
