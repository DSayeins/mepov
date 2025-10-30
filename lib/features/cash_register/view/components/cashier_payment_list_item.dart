import 'package:flutter/material.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/cash_register/view/components/cash_register_cart_list.dart';

class CashierPaymentListItem extends StatelessWidget {
  const CashierPaymentListItem({super.key, required this.payment, this.index});

  final Payment payment;
  final index;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text("${index + 1}"),
      trailing: IconButton(
        onPressed: () {
          showDialog(
              context: context,
              builder: (context) {
                return const CashierCartList();
              });
        },
        icon: const Icon(Icons.history),
      ),
    );
  }
}
