import 'package:flutter/material.dart';
import 'package:mepov/features/cash_register/view/components/cashier_list_section.dart';
import 'package:mepov/features/cash_register/view/components/cashier_payment_section.dart';
import 'package:mepov/features/cash_register/view/components/cashier_expense_section.dart';

class CashierBody extends StatelessWidget {
  const CashierBody({super.key});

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
              child: CashierListSection(),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: CashierPaymentSection()),
                  SizedBox(height: 10),
                  Expanded(child: CashierSpentSection()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
