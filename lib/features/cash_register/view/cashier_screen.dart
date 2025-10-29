import 'package:flutter/material.dart';
import 'package:mepov/features/cash_register/view/components/cashier_body.dart';

class CashierScreen extends StatelessWidget {
  const CashierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        CashierBody(),
      ],
    );
  }
}
