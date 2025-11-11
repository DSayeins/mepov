import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/transaction/view/bloc/transaction_bloc.dart';

class SalePriceView extends StatefulWidget {
  const SalePriceView({super.key});

  @override
  State<SalePriceView> createState() => _SalePriceViewState();
}

class _SalePriceViewState extends State<SalePriceView> {
  int amount = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "Total: ",
          textAlign: TextAlign.end,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        Expanded(
          child: BlocBuilder<SaleBloc, SaleState>(
            builder: (context, state) {
              if (state is SaleUpdated) {
                amount = state.amount;

                context.read<TransactionBloc>().add(TransactionRefresh(amount));
              }

              return Text(
                Convert.intToCurrency(amount),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
                textAlign: TextAlign.end,
              );
            },
          ),
        ),
      ],
    );
  }
}
