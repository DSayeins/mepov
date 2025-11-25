import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/not_authorized.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/cashier/view/cashier_screen.dart';
import 'package:mepov/features/credit/view/credit_screen.dart';
import 'package:mepov/features/dashboard/view/dashboard_screen.dart';
import 'package:mepov/features/expense/view/expense_screen.dart';
import 'package:mepov/features/products/view/product_screen.dart';
import 'package:mepov/features/sale/home/view/sale_screen.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';
import 'package:mepov/features/user/views/user_screen.dart';

class AppScreen extends StatefulWidget {
  const AppScreen({super.key, required this.user});

  final User user;

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int index = 0;

  User get user => widget.user;

  List<Widget?> widgets = [];

  final style = TextStyle(color: Colors.white);

  @override
  void initState() {
    super.initState();
    context.read<AppBloc>().add(AppInit());
    widgets = [
      DashboardScreen(user: user),
      ProductScreen(user: user),
      const SaleScreen(),
      const ExpenseScreen(),
      user.role == 'admin' ? CashierScreen(role: user.role) : NotAuthorized(),
      const CreditScreen(),
      user.role == 'admin' ? UserScreen() : NotAuthorized(),
      null,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NavigationRail(
          destinations: [
            NavigationRailDestination(
              icon: Icon(Icons.dashboard),
              label: Text("Tableau de bord", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(FontAwesomeIcons.boxesPacking),
              label: Text("Article", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(FontAwesomeIcons.shop),
              label: Text("Vente", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(Icons.money),
              label: Text("Dépense", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(FontAwesomeIcons.clockRotateLeft),
              label: Text("Historique \n de caisse", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(FontAwesomeIcons.creditCard),
              label: Text("Crédit", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(FontAwesomeIcons.person),
              label: Text("Utilisateur", style: style),
            ),
            NavigationRailDestination(
              icon: FaIcon(Icons.logout),
              label: Text("Deconnexion", style: style),
            ),
          ],
          labelType: NavigationRailLabelType.selected,
          backgroundColor: Colors.black,
          selectedIndex: index,
          onDestinationSelected: (x) {
            setState(() {
              index = x;
            });

            if (index == widgets.length - 1) {
              showDialog(
                context: context,
                builder: (ctx) => QuestionDialog(
                  question: "Voulez-vous deconnecter ?",
                  action: () {
                    context.read<AuthBloc>().add(AuthLogout(user.id));
                    Navigator.pop(ctx);
                  },
                ),
              );
            }
          },
        ),
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.grey[300]),
            child: widgets[index] ?? Placeholder(),
          ),
        ),
      ],
    );
  }
}
