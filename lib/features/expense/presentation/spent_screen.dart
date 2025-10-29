import 'package:flutter/material.dart';
import 'package:mepov/features/expense/presentation/components/spent_body.dart';
import 'package:mepov/features/expense/presentation/components/spent_search_section.dart';

class SpentScreen extends StatelessWidget {
  const SpentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SpentSearchSection(),
        Divider(),
        SpentBody(),
      ],
    );
  }
}
