import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/features/stock_history/presentation/bloc/stock_history_bloc.dart';

class StockHistoryScreen extends StatefulWidget {
  const StockHistoryScreen({super.key, required this.id});

  final int id;

  @override
  State<StockHistoryScreen> createState() => _StockHistoryScreenState();
}

class _StockHistoryScreenState extends State<StockHistoryScreen> {
  @override
  void initState() {
    context.read<StockHistoryBloc>().add(HistoryFetchList(stockId: widget.id));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        Text('Historique', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 20),
        BlocBuilder<StockHistoryBloc, StockHistoryState>(
          builder: (context, state) {
            List<StockHistory> stockHistories = [];

            if (state is StockHistoryLoaded) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is StockHistoryFetchedList) {
              stockHistories = state.actions;
            }

            return stockHistories.isEmpty
                ? Text(AppText.noDataFound)
                : SizedBox(
                    height: 300,
                    width: 300,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: stockHistories.length,
                      itemBuilder: (context, index) {
                        var history = stockHistories[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 500 + (index * 100)),
                          builder: (context, value, child) => Opacity(
                            opacity: value,
                            child: child,
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(history.title),
                                  Text("Quantité: ${history.quantity}"),
                                  Text("Provenance: ${history.origin!}"),
                                  Text("Destination: ${history.destination!}"),
                                  Text("Date: ${history.date}"),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
          },
        ),
      ],
    );
  }
}
