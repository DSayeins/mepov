import 'package:flutter/material.dart';
import 'package:mepov/cores/components/height.dart';

class OutOfStockSection extends StatelessWidget {
  const OutOfStockSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            "Rupture de stock",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Height(),
          Expanded(
            child: Placeholder(),
          ),
        ]),
      ),
    );
  }
}
