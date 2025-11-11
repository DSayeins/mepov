import 'package:flutter/material.dart';
import 'package:mepov/cores/components/medium_title.dart';

class CashierDetailScreen extends StatelessWidget {
  const CashierDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: MediumTitle(text: ""),
      children: [
        SizedBox(
          width: 800,
          height: 600,
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(tabs: []),
                TabBarView(
                  children: [],
                )
              ],
            ),
          ),
        )
      ],
    );
  }
}
