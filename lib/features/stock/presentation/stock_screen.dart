import 'package:flutter/material.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/features/stock/presentation/components/stock_list_view.dart';
import 'package:mepov/features/stock/presentation/components/stock_search_form.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        StockSearchForm(),
        Height(),
        StockListView(),
      ],
    );
  }
}
