import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/small_title.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock/presentation/bloc/stock_bloc.dart';

class StockAddForm extends StatefulWidget {
  const StockAddForm({super.key, required this.stock});

  final StockData stock;

  @override
  State<StockAddForm> createState() => _StockAddFormState();
}

class _StockAddFormState extends State<StockAddForm> {
  final key = GlobalKey<FormState>();

  final quantityController = TextEditingController();
  final originController = TextEditingController();

  StockData get stockData => widget.stock;
  bool process = false;

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
    originController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Nouveau stock"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 300,
          child: Form(
            key: key,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SmallTitle(text: stockData.name),
                Height(),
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
                Height(),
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
                Height(),
                BlocConsumer<StockBloc, StockState>(
                  listener: (context, state) {
                    if (state is StockProcess) {
                      process = true;
                    } else if (state is StockSuccess) {
                      process = false;
                      context.read<StockBloc>().add(StockGetList());
                      Navigator.pop(context);
                    } else if (state is StockError) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (key.currentState!.validate()) {
                                final quantity =
                                    Convert.toint(quantityController.text);
                                final origin = originController.text;

                                context.read<StockBloc>().add(StockAdd(
                                      stockData,
                                      {
                                        'quantity': quantity,
                                        'origin': origin,
                                      },
                                    ));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                    );
                  },
                ),
              ],
            ),
          ),
        )
      ],
    );
  }
}
