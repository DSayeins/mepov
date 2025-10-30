import 'package:flutter/material.dart';
import 'package:mepov/features/refund/presentation/components/refund_body_section.dart';
import 'package:mepov/features/refund/presentation/components/refund_search_section.dart';

class RefundScreen extends StatelessWidget {
  const RefundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        RefundSearchSection(),
        Divider(),
        RefundBodySection(),
      ],
    );
  }
}
