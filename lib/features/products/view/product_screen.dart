import 'package:flutter/material.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/features/products/view/components/product_header_view.dart';
import 'package:mepov/features/products/view/components/product_list_view.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          ProductHeaderView(),
          Height(),
          ProductListView(),
        ],
      ),
    );
  }
}
