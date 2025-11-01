import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock/presentation/components/stock_add_form.dart';
import 'package:mepov/features/stock/presentation/components/stock_edit_form.dart';
import 'package:mepov/features/stock/presentation/components/stock_retrieve_form.dart';
import 'package:mepov/features/stock_history/stock_history_view.dart';

class StockListItem extends StatelessWidget {
  const StockListItem({
    super.key,
    required this.stockData,
    required this.index,
  });

  final StockData stockData;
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
          title: Text(
            stockData.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Quantité: "),
              Text(
                "${stockData.quantity}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Width(),
              const Text("Prix de vente: "),
              Text(
                Convert.intToCurrency(stockData.price),
                style: TextStyle(fontWeight: FontWeight.bold),
              )
            ],
          ),
          trailing: PopupMenuButton(
            itemBuilder: (ctx) {
              return [
                PopupMenuItem(
                  value: 'edit',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => StockEditForm(stock: stockData),
                    );
                  },
                  child: Row(
                    children: [Icon(Icons.edit), Width(), Text("Modifier")],
                  ),
                ),
                PopupMenuItem(
                  value: 'add',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => StockAddForm(stock: stockData),
                    );
                  },
                  child: Row(
                    children: [
                      Icon(FontAwesomeIcons.plus),
                      Width(),
                      Text("Ajouter")
                    ],
                  ),
                ),
                PopupMenuItem(
                    value: 'add',
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) =>
                            StockRetrieveForm(stock: stockData),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(FontAwesomeIcons.minus),
                        Width(),
                        Text("Retirer")
                      ],
                    )),
                PopupMenuItem(
                  value: 'history',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) =>
                          StockHistoryView(stockData: stockData),
                    );
                  },
                  child: Row(
                    children: [
                      Icon(Icons.history),
                      Width(),
                      Text("Historique")
                    ],
                  ),
                ),
              ];
            },
          ),
        ),
      ),
    );
  }
}
