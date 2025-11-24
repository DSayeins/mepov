import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/features/sale/home/view/components/sale_price_view.dart';
import 'package:mepov/features/sale/transaction/view/bloc/transaction_bloc.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_credit_form.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_refund_form.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_sale_form.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  var saveProcess = false;
  var refundProcess = false;

  int amount = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          SalePriceView(),
          Height(),
          Row(
            children: [
              Expanded(
                child: BlocBuilder<TransactionBloc, TransactionState>(
                  builder: (context, state) {
                    if (state is TransactionUpdated) {
                      amount = state.amount;
                    }

                    return OutlinedButton.icon(
                      onPressed: amount == 0
                          ? null
                          : () {
                              showDialog(
                                context: context,
                                builder: (ctx) => TransactionRefundForm(amount: amount),
                              );
                            },
                      label: Text("Remboursement"),
                    );
                  },
                ),
              ),
              Width(),
              Expanded(
                child: BlocBuilder<TransactionBloc, TransactionState>(
                  builder: (context, state) {
                    if (state is TransactionUpdated) {
                      amount = state.amount;
                    }

                    return OutlinedButton.icon(
                      onPressed: amount == 0
                          ? null
                          : () {
                              showDialog(
                                context: context,
                                builder: (ctx) => TransactionCreditForm(amount: amount),
                              );
                            },
                      label: Text("Crédit"),
                    );
                  },
                ),
              ),
              Width(),
              Expanded(
                child: BlocBuilder<TransactionBloc, TransactionState>(
                  builder: (context, state) {
                    if (state is TransactionUpdated) {
                      amount = state.amount;
                    }

                    return FilledButton.icon(
                      onPressed: amount == 0
                          ? null
                          : () {
                              showDialog(
                                context: context,
                                builder: (ctx) => TransactionSaleForm(amount: amount),
                              );
                            },
                      label: Text("Vente"),
                      icon: Icon(FontAwesomeIcons.moneyBillTransfer),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
