import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/small_title.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock/presentation/bloc/stock_bloc.dart';

class StockEditForm extends StatefulWidget {
  const StockEditForm({super.key, required this.stock});

  final StockData stock;

  @override
  State<StockEditForm> createState() => _StockEditFormState();
}

class _StockEditFormState extends State<StockEditForm> {
  final formKey = GlobalKey<FormState>();
  final priceController = TextEditingController();

  bool process = false;

  StockData get stockData => widget.stock;

  @override
  void initState() {
    super.initState();

    priceController.text = Convert.intToCurrency(stockData.price);
  }

  @override
  void dispose() {
    super.dispose();
    priceController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const Text('Modifier le stock'),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 300,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SmallTitle(text: stockData.name),
                Height(),
                CustomTextFormField(
                  controller: priceController,
                  title: "Prix de vente",
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    if (value.isEmpty) return;
                    final intValue = Convert.currencyToInt(value);

                    priceController.value = TextEditingValue(
                      text: Convert.intToCurrency(intValue),
                      selection: TextSelection.collapsed(
                        offset: Convert.intToCurrency(intValue).length - 4,
                      ),
                    );
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (Convert.currencyToInt(value) <= 0) {
                      return AppText.equalToZero;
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
                    } else if (state is StockError) {
                      process = false;
                    } else if (state is StockProcess) {
                      process = true;
                    }
                  },
                  builder: (context, state) {
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formKey.currentState!.validate()) {
                                context
                                    .read<StockBloc>()
                                    .add(StockUpdate(stockData.copyWith(
                                      price: Convert.currencyToInt(
                                        priceController.text,
                                      ),
                                    )));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.update),
                      icon: const Icon(Icons.save),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
