import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/features/bring_back/presentation/bring_back_screen.dart';
import 'package:mepov/features/cash_register/presentation/cash_register_screen.dart';
import 'package:mepov/features/dashboard/view/dashboard_screen.dart';
import 'package:mepov/features/products/presentation/product_screen.dart';
import 'package:mepov/features/expense/presentation/spent_screen.dart';
import 'package:mepov/features/sale/home/presentation/sale_screen.dart';
import 'package:mepov/features/stocks/presentation/stock_screen.dart';

class AppScreen extends StatefulWidget {
  const AppScreen({super.key});

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int index = 0;

  List<Widget> widgets = [
    const DashboardScreen(),
    const SaleScreen(),
    const ProductScreen(),
    const StockScreen(),
    const CashRegisterScreen(),
    const SpentScreen(),
    const BringBackScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                label: Text("Tableau de bord"),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.cashRegister),
                label: Text("Vente"),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.boxesPacking),
                label: Text("Article"),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.store),
                label: Text("Stock"),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.clockRotateLeft),
                label: Text("Historique \n de caisse"),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.moneyBillTrendUp),
                label: Text("Dépenses"),
              ),
              NavigationRailDestination(
                icon: FaIcon(FontAwesomeIcons.backwardStep),
                label: Text("Retour produit"),
              ),
            ],
            labelType: NavigationRailLabelType.all,
            selectedIndex: index,
            onDestinationSelected: (x) {
              setState(() {
                index = x;
              });
            },
          ),
          Expanded(
            flex: 4,
            child: Background(
              child: widgets[index],
            ),
          ),
        ],
      ),
    );
  }
}
