import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';

class CreditPaymentCreateForm extends StatefulWidget {
  const CreditPaymentCreateForm({super.key, required this.credit});

  final CreditData credit;

  @override
  State<CreditPaymentCreateForm> createState() => _CreditPaymentCreateFormState();
}

class _CreditPaymentCreateFormState extends State<CreditPaymentCreateForm> {
  final formkey = GlobalKey<FormState>();

  final toPaidController = TextEditingController();
  final amountController = TextEditingController();
  final remainController = TextEditingController();

  late CreditData credit;
  bool process = false;

  final methods = ['espèce', 'nita', 'amanata'];
  String? selectedMethod;

  @override
  void initState() {
    super.initState();

    credit = widget.credit;
    selectedMethod = methods.first;
    toPaidController.text = Convert.intToCurrency(credit.remain);
    remainController.text = Convert.intToCurrency(credit.remain);
  }

  @override
  void dispose() {
    super.dispose();
    toPaidController.dispose();
    remainController.dispose();
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField(
                  initialValue: selectedMethod,
                  decoration: customInputDecoration(label: "Méthode"),
                  items: methods.map((method) => DropdownMenuItem(value: method, child: Text(method))).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedMethod = value;
                    });
                  },
                ),
                Height(),
                TextFormField(
                  controller: toPaidController,
                  decoration: customInputDecoration(label: "Montant à payer"),
                  readOnly: true,
                ),
                Height(),
                TextFormField(
                  controller: amountController,
                  decoration: customInputDecoration(label: "Montant"),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intvalue = Convert.toint(value);
                      final remain = credit.remain - intvalue;

                      if (remain < 0) {
                        showDialog(
                          context: context,
                          builder: (ctx) => ErrorDialog(content: "Le montant saisi est supérieur au montant à payer."),
                        );

                        amountController.text = '';
                        remainController.text = Convert.intToCurrency(credit.remain);

                        return;
                      }

                      final currency = Convert.intToCurrency(intvalue);

                      remainController.text = Convert.intToCurrency(remain);

                      amountController.value = TextEditingValue(
                        text: currency,
                        selection: TextSelection.collapsed(offset: currency.length - 4),
                      );
                    } else {
                      remainController.text = Convert.intToCurrency(credit.remain);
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
                  controller: remainController,
                  decoration: customInputDecoration(label: "Montant restant"),
                  readOnly: true,
                ),
                Height(),
                BlocConsumer<CreditBloc, CreditState>(
                  listener: (context, state) {
                    if (state is CreditSuccess) {
                      process = false;

                      context.read<CreditBloc>().add(CreditGetPayments(credit.id));
                      amountController.clear();
                      Navigator.pop(context);
                    } else if (state is CreditFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    if (state is CreditProcess) {
                      process = true;
                    }
                    return FilledButton(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final remain = Convert.toint(remainController.text);
                                final amount = Convert.toint(amountController.text);

                                context.read<CreditBloc>().add(
                                  CreditStorePayment({
                                    'remain': remain,
                                    'amount': amount,
                                    'method': selectedMethod,
                                    'saleId': credit.id,
                                  }),
                                );
                              }
                            },
                      child: Text(AppText.save),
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
