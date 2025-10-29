import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/_shared/components/custom_button.dart';
import 'package:mepov/features/_shared/components/custom_question_dialog.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/sale/payment/presentation/bloc/payment_bloc.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/home/presentation/bloc/sale_bloc.dart';

class SalePaymentSection extends StatefulWidget {
  const SalePaymentSection({super.key});

  @override
  State<SalePaymentSection> createState() => _SalePaymentSectionState();
}

class _SalePaymentSectionState extends State<SalePaymentSection> {
  var processing = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "Montant total: ",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Container(
                padding: const EdgeInsets.all(10),
                width: 200,
                decoration: const BoxDecoration(
                  border: Border.fromBorderSide(BorderSide()),
                ),
                child: BlocConsumer<PaymentBloc, PaymentState>(
                  builder: (context, state) {
                    int amount = 0;

                    if (state is PaymentUpdated) {
                      amount = state.amount;
                    }

                    return Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        Convert.toCurrency(amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    );
                  },
                  listener: (context, state) {
                    if (state is PaymentProcessing) {
                      print(processing);

                      setState(() {
                        processing = state.state;
                      });
                    }

                    if (state is PaymentExceptionCatched) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          content: Text(state.message),
                        ),
                      );
                    }

                    if (state is PaymentNotifier) {
                      context.read<CartBloc>().add(CartEmptyEvent());
                      context.read<SaleBloc>().add(SaleDisplayListEvent());
                      context
                          .read<CashRegisterBloc>()
                          .add(CashRegisterGetLastEvent());
                    }
                  },
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomButton(
                trigger: processing
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return CustomDialog(
                              contentName:
                                  "Voulez-vous effectuer ce paiement ?",
                              action: () {
                                context.read<PaymentBloc>().add(SavePayment());
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        );
                      },
                title: "Encaisser",
                processing: processing,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              BlocBuilder<CashRegisterBloc, CashRegisterState>(
                builder: (context, state) {
                  Cashier? last;

                  if (state is CashRegisterFetchLast) {
                    last = state.last;
                  }

                  return Text(
                    "Gains: ${Convert.toCurrency(last != null ? last.amount + last.spent : 0)} | Dépenses: ${Convert.toCurrency(last != null ? last.spent : 0)} | Reste: ${Convert.toCurrency(last != null ? last.amount : 0)}",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ],
          )
        ],
      ),
    );
  }
}
