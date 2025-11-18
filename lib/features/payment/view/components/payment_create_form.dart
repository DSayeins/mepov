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
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';

class PaymentCreateForm extends StatefulWidget {
  const PaymentCreateForm({super.key, required this.data});

  final Map<String, int> data;

  @override
  State<PaymentCreateForm> createState() => _PaymentCreateFormState();
}

class _PaymentCreateFormState extends State<PaymentCreateForm> {
  Map<String, int> get data => widget.data;
  final formkey = GlobalKey<FormState>();

  bool process = false;

  final remainController = TextEditingController();
  final amountController = TextEditingController();
  final newController = TextEditingController();
  late int remain;
  late int transactionId;

  @override
  void initState() {
    super.initState();

    final amount = Convert.intToCurrency(data['remain']!);
    remain = data['remain'] as int;
    transactionId = data['id'] as int;

    remainController.text = amount;
    newController.text = amount;
  }

  @override
  void dispose() {
    super.dispose();

    remainController.dispose();
    amountController.dispose();
    newController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Paiement"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 350,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: remainController,
                  decoration: customInputDecoration(label: "Montant à payer"),
                  readOnly: true,
                ),
                Height(),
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
                          offset: currency.length - 4,
                        ),
                      );

                      if (intvalue <= remain) {
                        final newInt = remain - intvalue;
                        newController.text = Convert.intToCurrency(newInt);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          errorSnackbar(
                            message:
                                "Impossible d'entrer un montant supérieur au montant restant.",
                          ),
                        );

                        final reset = Convert.intToCurrency(remain);

                        amountController.text = '';
                        newController.text = reset;
                      }
                    } else {
                      newController.text = Convert.intToCurrency(remain);
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value == '0 CFA') {
                      return AppText.equalToZero;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: newController,
                  decoration: customInputDecoration(label: "Restant"),
                  readOnly: true,
                ),
                Height(),
                BlocConsumer<PaymentBloc, PaymentState>(
                  listener: (context, state) {
                    if (state is PaymentSuccess) {
                      amountController.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        successSnackbar(message: "Un Paiement a été créer"),
                      );

                      context
                          .read<TransactionHistoryBloc>()
                          .add(TransactionHistoryGetAll());
                      Navigator.pop(context);
                    }
                  },
                  builder: (context, state) {
                    if (state is PaymentProcess) {
                      process = true;
                    } else if (state is PaymentSuccess) {
                      process = false;
                    } else if (state is PaymentFail) {
                      process = false;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                context.read<PaymentBloc>().add(PaymentStore({
                                      'transactionId': transactionId,
                                      'amount': Convert.currencyToInt(
                                          amountController.text),
                                      'type': 'espèce',
                                      'remain': Convert.currencyToInt(
                                          newController.text),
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
