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
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();

  Expense get expense => widget.expense;

  @override
  void initState() {
    super.initState();
    _amountController.text = Convert.intToCurrency(expense.amount);
    _descController.text = expense.description;
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final updated = expense.copyWith(
        amount: Convert.toint(_amountController.text),
        description: _descController.text,
      );
      context.read<ExpenseBloc>().add(ExpenseUpdate(updated));
    }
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
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextFormField(
                  controller: _amountController,
                  title: "Montant",
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final currencyValue = Convert.intToCurrency(Convert.toint(value));
                      _amountController.value = TextEditingValue(
                        text: currencyValue,
                        selection: TextSelection.collapsed(offset: currencyValue.length - 4),
                      );
                    }
                  },
                  validator: (e) {
                    if (e!.isEmpty) return AppText.emptyField;
                    if (e == '0') return AppText.equalToZero;
                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: _descController,
                  decoration: customInputDecoration(label: "Description"),
                  maxLines: 3,
                  validator: (e) {
                    if (e!.isEmpty) return AppText.emptyField;
                    if (e.length < 3) return AppText.toShort;
                    return null;
                  },
                ),
                Height(),
                BlocListener<ExpenseBloc, ExpenseState>(
                  listener: (context, state) {
                    if (state is ExpenseSuccess) {
                      _amountController.clear();
                      _descController.clear();
                    }
                  },
                  child: BlocBuilder<ExpenseBloc, ExpenseState>(
                    builder: (context, state) {
                      final isProcessing = state is ExpenseProcessing;
                      return FilledButton.icon(
                        onPressed: isProcessing ? null : () => _submit(context),
                        label: Text(isProcessing ? AppText.process : AppText.update),
                        icon: const Icon(Icons.save),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
