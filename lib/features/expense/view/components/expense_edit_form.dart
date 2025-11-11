import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';

class ExpenseEditForm extends StatefulWidget {
  const ExpenseEditForm({super.key, required this.expense});

  final Expense expense;

  @override
  State<ExpenseEditForm> createState() => _ExpenseEditFormState();
}

class _ExpenseEditFormState extends State<ExpenseEditForm> {
  final formkey = GlobalKey<FormState>();
  final descController = TextEditingController();
  final amountController = TextEditingController();

  bool process = false;

  Expense get expense => widget.expense;

  @override
  void initState() {
    super.initState();

    amountController.text = Convert.intToCurrency(expense.amount);
    descController.text = expense.description;
  }

  @override
  void dispose() {
    super.dispose();
    descController.dispose();
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Modifier une dépense"),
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
                    } else if (state is ExpenseProcess) {
                      process = true;
                    } else if (state is ExpenseFail) {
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
                      label: Text(process ? AppText.process : AppText.update),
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
