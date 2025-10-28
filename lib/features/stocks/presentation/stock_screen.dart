import 'package:flutter/material.dart';
import 'package:mepov/features/stocks/presentation/components/stock_list.dart';
import 'package:mepov/features/stocks/presentation/components/stock_search_form.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        StockSearchForm(),
        Divider(),
        StockList(),
      ],
    );
  }
}
