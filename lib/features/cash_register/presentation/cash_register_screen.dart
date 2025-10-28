import 'package:flutter/material.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_body.dart';

class CashRegisterScreen extends StatelessWidget {
  const CashRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        CashRegisterBody(),
      ],
    );
  }
}
