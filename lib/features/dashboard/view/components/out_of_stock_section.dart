import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/_bloc/out_of_stock/out_of_stock_bloc.dart';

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
          const SizedBox(height: 10),
          Expanded(
            child: BlocConsumer<OutOfStockBloc, OutOfStockState>(
              builder: (context, state) {
                List<Stock> stocks = [];

                if (state is OutOfStockDisplay) {
                  stocks = state.stocks;
                }

                return stocks.isEmpty
                    ? Center(
                        child: Text(AppText.noDataFound),
                      )
                    : ListView.builder(
                        itemBuilder: (context, index) {
                          final stock = stocks[index];
                          return Container(
                            margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: stock.quantity > 25 ? Colors.orange : Colors.red,
                            ),
                            child: ListTile(
                              title: Text(
                                "${stock.name} (${stock.description})",
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              subtitle: Text(
                                "${stock.quantity}",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                        itemCount: stocks.length,
                      );
              },
              listener: (context, state) {},
            ),
          ),
        ]),
      ),
    );
  }
}
