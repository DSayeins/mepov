import 'package:flutter/material.dart';
import 'package:mepov/cores/components/add_button.dart';
import 'package:mepov/cores/components/history_button.dart';
import 'package:mepov/cores/components/retrieve_button.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/stocks/presentation/components/stock_form_add.dart';
import 'package:mepov/features/stocks/presentation/components/stock_form_retrieve.dart';

class StockListItem extends StatelessWidget {
  const StockListItem({
    super.key,
    required this.stock,
    required this.index,
  });

  final Stock stock;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index * 100)),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: child,
        );
      },
      child: Container(
        margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          border: Border.all(width: 2),
        ),
        child: ListTile(
          title: Text(""),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AddButton(
                action: () {
                  showDialog(
                      context: context,
                      builder: (context) => StockFormAdd(stock: stock));
                },
              ),
              RetrieveButton(
                action: () {
                  showDialog(
                      context: context,
                      builder: (context) => StockFormRetrieve(stock: stock));
                },
              ),
              HistoryButton(
                action: () {},
              ),
            ],
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Quantité: "),
              Text(
                "${stock.quantity}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
