import 'package:flutter/material.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/features/customer/view/customer_screen.dart';
import 'package:mepov/features/sale/cart/view/cart_screen.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_expense_form.dart';
import 'package:mepov/features/sale/transaction/view/transaction_screen.dart';
import 'package:mepov/features/sale/product/view/sale_product_screen.dart';

class SaleScreen extends StatelessWidget {
  const SaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Background(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LargeTitle(text: "Vente"),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => CustomerScreen(),
                      );
                    },
                    label: Text("Clients"),
                  ),
                  Width(),
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => TransactionExpenseForm(),
                      );
                    },
                    label: Text("Dépenses"),
                  ),
                ],
              )
            ],
          ),
        ),
        Height(),
        Expanded(
          child: Row(
            children: [
              Expanded(child: SaleProductScreen()),
              Width(value: 20),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: CartScreen()),
                    Height(),
                    TransactionScreen(),
                  ],
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
