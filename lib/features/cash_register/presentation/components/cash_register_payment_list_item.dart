import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_cart_list.dart';

class CashRegisterPaymentListItem extends StatelessWidget {
  const CashRegisterPaymentListItem({super.key, required this.payment, this.index});

  final Payment payment;
  final index;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text("${index + 1} - ${Convert.toCurrency(payment.amount)}"),
      trailing: IconButton(
        onPressed: () {
          context.read<CartBloc>().add(CartGetAllByPaymentEvent(payment.id!));

          showDialog(
              context: context,
              builder: (context) {
                return const CashRegisterCartList();
              });
        },
        icon: const Icon(Icons.history),
      ),
    );
  }
}
