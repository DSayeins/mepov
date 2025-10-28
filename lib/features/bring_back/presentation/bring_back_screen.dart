import 'package:flutter/material.dart';
import 'package:mepov/features/bring_back/presentation/components/bring_back_body_section.dart';
import 'package:mepov/features/bring_back/presentation/components/bring_back_search_section.dart';

class BringBackScreen extends StatelessWidget {
  const BringBackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        BringBackSearchSection(),
        Divider(),
        BringBackBodySection(),
      ],
    );
  }
}
