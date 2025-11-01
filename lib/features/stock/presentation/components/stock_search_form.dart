import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/features/stock/presentation/bloc/stock_bloc.dart';

class StockSearchForm extends StatefulWidget {
  const StockSearchForm({super.key});

  @override
  State<StockSearchForm> createState() => _StockSearchFormState();
}

class _StockSearchFormState extends State<StockSearchForm> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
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
                    context.read<StockBloc>().add(const StockSearch(''));
                  },
                  icon: const Icon(Icons.cancel),
                ),
              ),
              onChanged: (value) {
                context.read<StockBloc>().add(StockSearch(value));
              },
            ),
          ),
        ],
      ),
    );
  }
}
