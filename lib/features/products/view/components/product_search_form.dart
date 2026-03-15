import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

// ─────────────────────────────────────────────
//  PRODUCT SEARCH FORM
//  Wrapper d'AppSearchBar qui dispatch ProductSearch.
//  Le controller est géré par le parent (ProductScreen)
//  pour que _isSearching reste synchronisé.
// ─────────────────────────────────────────────

class ProductSearchForm extends StatelessWidget {
  const ProductSearchForm({super.key, required this.controller, this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppSearchBar(
      controller: controller,
      hint: 'Rechercher un produit par nom...',
      onChanged: (query) {
        context.read<ProductBloc>().add(ProductSearch(query));
        onChanged?.call(query);
      },
      onClear: () {
        context.read<ProductBloc>().add(const ProductSearch(''));
        onChanged?.call('');
      },
    );
  }
}
