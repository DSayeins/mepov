import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/features/sale/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/sale/payment/view/components/payment_save_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  var processing = false;

  int amount = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "Total: ",
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              BlocBuilder<PaymentBloc, PaymentState>(
                builder: (context, state) {
                  if (state is PaymentUpdated) {
                    amount = state.amount;
                  }

                  return Text(
                    Convert.intToCurrency(amount),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  );
                },
              ),
            ],
          ),
          Height(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              BlocBuilder<PaymentBloc, PaymentState>(
                builder: (context, state) {
                  return FilledButton(
                    onPressed: amount == 0
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (ctx) =>
                                  PaymentSaveScreen(amount: amount),
                            );
                          },
                    child: Text("Encaisser"),
                  );
                },
              )
            ],
          )
        ],
      ),
    );
  }
}
