import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/features/products/presentation/bloc/product_bloc.dart';

class ProductSearchForm extends StatefulWidget {
  const ProductSearchForm({super.key});

  @override
  State<ProductSearchForm> createState() => _ProductSearchFormState();
}

class _ProductSearchFormState extends State<ProductSearchForm> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 300,
            child: TextField(
              controller: searchController,
              decoration: customInputDecoration(
                label: "Recherche",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.text = '';
                    context.read<ProductBloc>().add(const ProductSearch(''));
                  },
                  icon: const Icon(Icons.cancel),
                ),
              ),
              onChanged: (value) {
                context.read<ProductBloc>().add(ProductSearch(value));
              },
            ),
          )
        ],
      ),
    );
  }
}
