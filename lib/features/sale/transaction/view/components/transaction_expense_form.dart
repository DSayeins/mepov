import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/error_snackbar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';

class TransactionExpenseForm extends StatefulWidget {
  const TransactionExpenseForm({super.key});

  @override
  State<TransactionExpenseForm> createState() => _TransactionExpenseFormState();
}

class _TransactionExpenseFormState extends State<TransactionExpenseForm> {
  final formkey = GlobalKey<FormState>();

  final amountController = TextEditingController();
  final descController = TextEditingController();

  bool process = false;

  @override
  void dispose() {
    super.dispose();
    amountController.dispose();
    descController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Ajouter une dépense"),
      contentPadding: const EdgeInsets.all(12),
      children: [
        SizedBox(
          width: 350,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: amountController,
                  decoration: customInputDecoration(label: "Montant"),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intvalue = Convert.toint(value);
                      final currency = Convert.intToCurrency(intvalue);
                      amountController.value = TextEditingValue(
                        text: currency,
                        selection: TextSelection.collapsed(
                            offset: currency.length - 4),
                      );
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value == '0') {
                      return AppText.equalToZero;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: descController,
                  decoration: customInputDecoration(label: "Description"),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<SaleBloc, SaleState>(
                  listener: (context, state) {
                    if (state is SaleSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        successSnackbar(message: "Une dépense a été ajouter."),
                      );

                      amountController.text = '';
                      descController.text = '';
                    } else if (state is SaleFail) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        errorSnackbar(message: state.message),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is SaleProcess) {
                      process = true;
                    } else if (state is SaleFail) {
                      process = false;
                    } else if (state is SaleSuccess) {
                      process = false;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final amount =
                                    Convert.toint(amountController.text);

                                context.read<SaleBloc>().add(SaleStoreExpense({
                                      'amount': amount,
                                      'description': descController.text,
                                      'status': 'valider',
                                      'type': 'dépense',
                                      'brut': amount,
                                      'discount': 0,
                                      'net': amount,
                                    }));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: Icon(Icons.save),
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
