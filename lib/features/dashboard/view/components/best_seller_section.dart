import 'package:flutter/material.dart';

class BestSellerSection extends StatelessWidget {
  const BestSellerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("10 meilleurs vente",
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Expanded(child: Placeholder()),
          ],
        ),
      ),
    );
  }
}
