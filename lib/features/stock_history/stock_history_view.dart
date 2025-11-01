import 'package:flutter/material.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock_history/entry/view/entry_view.dart';
import 'package:mepov/features/stock_history/exit/view/exit_view.dart';

class StockHistoryView extends StatefulWidget {
  const StockHistoryView({super.key, required this.stockData});

  final StockData stockData;

  @override
  State<StockHistoryView> createState() => _StockHistoryViewState();
}

class _StockHistoryViewState extends State<StockHistoryView> {
  StockData get stockData => widget.stockData;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Produit: ${stockData.name}"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        Container(
          width: 980,
          height: 600,
          decoration: BoxDecoration(
            border: Border.all(),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(tabs: [
                    Tab(icon: Icon(Icons.inbox), text: "Entrée de stock"),
                    Tab(icon: Icon(Icons.outbox), text: "Sortie de stock"),
                  ]),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TabBarView(
                        children: [
                          EntryView(stockId: stockData.id),
                          ExitView(stockId: stockData.id),
                        ],
                      ),
                    ),
                  )
                ],
              )),
        ),
      ],
    );
  }
}
