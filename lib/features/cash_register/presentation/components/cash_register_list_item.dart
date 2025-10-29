import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';

class CashRegisterListItem extends StatelessWidget {
  const CashRegisterListItem({super.key, required this.cashRegister});

  final Cashier cashRegister;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(cashRegister.number),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${cashRegister.date}"),
          Text(
              "Gains: ${Convert.toCurrency(cashRegister.amount)} | Dépenses: ${Convert.toCurrency(cashRegister.spent)}"),
        ],
      ),
      trailing: IconButton(
        onPressed: () {
          context
              .read<CashRegisterBloc>()
              .add(CashRegisterGetSpendsAndPaymentsEvent(cashRegister.id!));
        },
        icon: const Icon(Icons.remove_red_eye_sharp),
      ),
    );
  }
}
