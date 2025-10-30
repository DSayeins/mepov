import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/components/large_title.dart';

class CashierCartList extends StatelessWidget {
  const CashierCartList({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        LargeTitle(text: "Historique du Panier"),
        const SizedBox(height: 10),
      ],
    );
  }
}
