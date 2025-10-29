import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';

class SpentSearchSection extends StatelessWidget {
  const SpentSearchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 300,
            child: TextField(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
                labelText: "Recherche",
              ),
              onChanged: (value) {
                context.read<ExpenseBloc>().add(ExpenseSearchEvent(value));
              },
            ),
          ),
        ],
      ),
    );
  }
}
