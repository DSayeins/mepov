import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/features/transaction_history/view/components/transaction_history_list_view.dart';
import 'package:mepov/features/transaction_history/view/components/transaction_history_search_view.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Background(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LargeTitle(text: "Transactions"),
              OutlinedButton.icon(
                onPressed: () {},
                label: Text("Exporter vers excel"),
                icon: Icon(FontAwesomeIcons.fileExcel),
              )
            ],
          ),
        ),
        Height(),
        Expanded(
            child: Background(
          child: Column(
            children: [
              TransactionHistorySearchView(),
              Height(),
              Expanded(child: TransactionHistoryListView()),
            ],
          ),
        )),
      ],
    );
  }
}
