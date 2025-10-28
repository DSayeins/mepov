import 'package:flutter/material.dart';
import 'package:mepov/features/sale/cart/presentation/components/sale_cart_section.dart';
import 'package:mepov/features/sale/payment/presentation/components/sale_payment_section.dart';
import 'package:mepov/features/sale/stock/sale_stock_section.dart';

class SaleBody extends StatelessWidget {
  const SaleBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(width: 2),
                ),
                child: const SaleStockSection(),
              ),
            ),
            const SizedBox(width: 30),
            const Expanded(
              child: Column(
                children: [
                  SaleCartSection(),
                  SizedBox(height: 20),
                  SalePaymentSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
