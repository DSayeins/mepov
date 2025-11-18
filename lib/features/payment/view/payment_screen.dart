import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_snackbar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/small_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/payment/view/components/payment_create_form.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.transaction});

  final TransactionHistory transaction;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  TransactionHistory get transaction => widget.transaction;

  List<Payment> payments = [];
  int paid = 0;
  int remain = 0;

  @override
  void initState() {
    super.initState();
    context.read<PaymentBloc>().add(PaymentInit(transaction.id));
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 900,
          height: 600,
          child: Column(
            children: [
              Row(
                children: [SmallTitle(text: "Transaction")],
              ),
              Height(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CustomCell(
                      title: "Client",
                      value: transaction.fullname,
                    ),
                    CustomCell(
                      title: "Type",
                      value: transaction.type,
                    ),
                    CustomCell(
                      title: "Net",
                      value: Convert.intToCurrency(transaction.net),
                    ),
                    CustomCell(
                      title: "Statut",
                      value: transaction.status,
                    ),
                    CustomCell(
                      title: "Date",
                      value: Convert.dateToString(transaction.date),
                    ),
                  ],
                ),
              ),
              Height(value: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SmallTitle(text: "Paiements"),
                  BlocBuilder<PaymentBloc, PaymentState>(
                    builder: (context, state) {
                      if (state is PaymentExposeCalcul) {
                        paid = state.paid;
                        remain = state.remain;
                      }
                      return OutlinedButton.icon(
                        onPressed: remain <= 0
                            ? null
                            : () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => PaymentCreateForm(
                                    data: {
                                      'id': transaction.id,
                                      'remain': remain,
                                    },
                                  ),
                                );
                              },
                        label: Text("N. paiement"),
                        icon: Icon(Icons.add),
                      );
                    },
                  )
                ],
              ),
              Height(),
              Row(children: [
                BlocBuilder<PaymentBloc, PaymentState>(
                  builder: (context, state) {
                    if (state is PaymentExposeCalcul) {
                      paid = state.paid;
                      remain = state.remain;
                    }

                    return Text(
                      "Montant payer: ${Convert.intToCurrency(paid)} | Montant restant: ${Convert.intToCurrency(remain)}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                )
              ]),
              Height(),
              BlocConsumer<PaymentBloc, PaymentState>(
                listener: (context, state) {
                  if (state is PaymentFail) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      errorSnackbar(message: state.message),
                    );
                  }

                  if (state is PaymentSuccess) {
                    context
                        .read<PaymentBloc>()
                        .add(PaymentInit(transaction.id));
                  }
                },
                builder: (context, state) {
                  if (state is PaymentLoad) {
                    return CustomCircBar();
                  } else if (state is PaymentProvideData) {
                    payments = state.payments;
                    context
                        .read<PaymentBloc>()
                        .add(PaymentCalculate(payments, transaction.net));
                  }

                  return Expanded(
                    child: payments.isEmpty
                        ? TextNoDataFound()
                        : ListView.builder(
                            itemCount: payments.length,
                            itemBuilder: (context, index) {
                              final payment = payments[index];

                              return Container(
                                padding: const EdgeInsets.all(12),
                                margin:
                                    EdgeInsets.only(top: index > 0 ? 10 : 0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.blue.shade200,
                                ),
                                child: Row(
                                  children: [
                                    CustomCell(
                                      title: "Montant",
                                      value:
                                          Convert.intToCurrency(payment.amount),
                                    ),
                                    CustomCell(
                                      title: "Type",
                                      value: payment.type,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  );
                },
              )
            ],
          ),
        ),
      ],
    );
  }
}
