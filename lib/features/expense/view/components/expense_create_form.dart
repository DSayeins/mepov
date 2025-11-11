import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';

class ExpenseCreateForm extends StatefulWidget {
  const ExpenseCreateForm({super.key});

  @override
  State<ExpenseCreateForm> createState() => _ExpenseCreateFormState();
}

class _ExpenseCreateFormState extends State<ExpenseCreateForm> {
  final formkey = GlobalKey<FormState>();
  final descController = TextEditingController();
  final amountController = TextEditingController();

  bool process = false;

  @override
  void dispose() {
    super.dispose();
    descController.dispose();
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Créer une dépense"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextFormField(
                  controller: amountController,
                  title: "Montant",
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intValue = Convert.toint(value);
                      final currencyValue = Convert.intToCurrency(intValue);

                      amountController.value = TextEditingValue(
                        text: currencyValue,
                        selection: TextSelection.collapsed(
                          offset: currencyValue.length - 4,
                        ),
                      );
                    }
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
                ),
                Height(),
                TextFormField(
                  controller: descController,
                  decoration: customInputDecoration(label: "Description"),
                  maxLines: 3,
                  validator: (e) {
                    if (e!.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (e.length < 3) {
                      return AppText.toShort;
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<ExpenseBloc, ExpenseState>(
                  listener: (context, state) {
                    if (state is ExpenseSuccess) {
                      amountController.clear();
                      descController.clear();

                      context.read<ExpenseBloc>().add(ExpenseGetAll());
                    }
                  },
                  builder: (context, state) {
                    if (state is ExpenseSuccess) {
                      process = false;
                    }

                    if (state is ExpenseProcess) {
                      process = true;
                    }

                    if (state is ExpenseFail) {
                      process = false;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final amount =
                                    Convert.toint(amountController.text);
                                final description = descController.text;

                                context.read<ExpenseBloc>().add(ExpenseStore({
                                      'amount': amount,
                                      'description': description,
                                    }));
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: Icon(Icons.save),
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
