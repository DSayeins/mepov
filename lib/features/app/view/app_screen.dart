import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/features/refund/presentation/refund_screen.dart';
import 'package:mepov/features/cash_register/view/cashier_screen.dart';
import 'package:mepov/features/dashboard/view/dashboard_screen.dart';
import 'package:mepov/features/products/view/product_screen.dart';
import 'package:mepov/features/expense/view/spent_screen.dart';
import 'package:mepov/features/stocks/presentation/stock_screen.dart';

class AppScreen extends StatefulWidget {
  const AppScreen({super.key});

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int index = 0;

  List<Widget?> widgets = [
    const DashboardScreen(),
    null,
    const ProductScreen(),
    const StockScreen(),
    const CashierScreen(),
    null,
    const SpentScreen(),
    const RefundScreen(),
  ];

  final style = TextStyle(color: Colors.white);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            destinations: [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                label: Text("Tableau de bord", style: style),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.shop),
                label: Text("Vente", style: style),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.boxesPacking),
                label: Text("Article", style: style),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.warehouse),
                label: Text("Stock", style: style),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.clockRotateLeft),
                label: Text("Historique \n de caisse", style: style),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.moneyBillTrendUp),
                label: Text("Dépenses", style: style),
              ),
              NavigationRailDestination(
                icon: FaIcon(Icons.currency_exchange),
                label: Text("Remboursement", style: style),
              ),
            ],
            labelType: NavigationRailLabelType.selected,
            backgroundColor: Colors.black,
            selectedIndex: index,
            onDestinationSelected: (x) {
              setState(() {
                index = x;
              });
            },
          ),
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey[300],
              ),
              child: widgets[index] ?? Placeholder(),
            ),
          ),
        ],
      ),
    );
  }
}
