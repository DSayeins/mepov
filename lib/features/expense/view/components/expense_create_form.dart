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
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.read<ExpenseBloc>().add(
        ExpenseStore(
          amount: Convert.toint(_amountController.text),
          description: _descController.text,
        ),
      );
    }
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
                        label: Text(isProcessing ? AppText.process : AppText.save),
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
