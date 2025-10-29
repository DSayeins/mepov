import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';

class SpentFormAdd extends StatefulWidget {
  const SpentFormAdd({super.key});

  @override
  State<SpentFormAdd> createState() => _SpentFormAddState();
}

class _SpentFormAddState extends State<SpentFormAdd> {
  final _formkey = GlobalKey<FormState>();
  final descController = TextEditingController();
  final amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CashierBloc>().add(CashierGetLast());
  }

  @override
  void dispose() {
    super.dispose();
    descController.dispose();
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CashierBloc, CashierState>(
      builder: (context, state) {
        late Cashier cashregister;

        if (state is CashierProvideLast) {
          cashregister = state.last;
        }

        return Form(
          key: _formkey,
          child: SimpleDialog(
            contentPadding: const EdgeInsets.all(20),
            children: [
              Text(
                "Ajouter une dépense",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 15),
              CustomTextFormField(
                controller: descController,
                title: "Description",
                validator: (e) {
                  if (e!.isEmpty) {
                    return AppText.emptyField;
                  }

                  if (e.length < 3) {
                    return "La description est très courte.";
                  }

                  return null;
                },
              ),
              const SizedBox(height: 15),
              CustomTextFormField(
                controller: amountController,
                title: "Montant",
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (e) {
                  if (e!.isEmpty) {
                    return AppText.emptyField;
                  }

                  if (e == '0') {
                    return "Cette valeur doit etre supérieur à zéro";
                  }

                  return null;
                },
              ),
              const SizedBox(height: 15),
              OutlinedButton(
                onPressed: () {
                  if (_formkey.currentState!.validate()) {
                    final amount = int.parse(amountController.text);
                    final date = DateTime.now();
                    final description = descController.text;

                    final spent = Expense(
                      id: 0,
                      cashRegisterId: 0,
                      amount: amount,
                      date: date,
                      description: description,
                    );

                    context.read<ExpenseBloc>().add(ExpenseAddEvent(spent));

                    descController.clear();
                    amountController.clear();
                  }
                },
                child: const Text("Enregistrer"),
              ),
            ],
          ),
        );
      },
    );
  }
}
