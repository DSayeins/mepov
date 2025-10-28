import 'package:flutter/material.dart';
import 'package:mepov/features/products/presentation/components/product_list.dart';
import 'package:mepov/features/products/presentation/components/product_search_form.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          ProductSearchForm(),
          Divider(),
          ProductList(),
        ],
      ),
    );
  }
}
