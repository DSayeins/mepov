import 'package:flutter/material.dart';
import 'package:mepov/features/sale/home/presentation/components/sale_body.dart';
import 'package:mepov/features/sale/home/presentation/components/sale_search_form.dart';

class SaleScreen extends StatelessWidget {
  const SaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SaleSearchForm(),
        Divider(),
        SaleBody(),
      ],
    );
  }
}
