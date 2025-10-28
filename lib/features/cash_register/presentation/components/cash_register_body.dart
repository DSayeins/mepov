import 'package:flutter/material.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_list_section.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_payment_section.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_spent_section.dart';

class CashRegisterBody extends StatelessWidget {
  const CashRegisterBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Expanded(
              child: CashRegisterListSection(),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: CashRegisterPaymentSection()),
                  SizedBox(height: 10),
                  Expanded(child: CashRegisterSpentSection()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
