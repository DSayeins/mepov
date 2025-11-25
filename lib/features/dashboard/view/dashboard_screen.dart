import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/dashboard/view/components/last_sale_section.dart';
import 'package:mepov/features/dashboard/view/components/dayli_summary.dart';
import 'package:mepov/features/dashboard/view/components/out_of_stock_section.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.user});

  final User user;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  User get user => widget.user;

  int amount = 0;
  int expense = 0;
  int refund = 0;

  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(DashboardInit());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Background(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${DateTime.now()}", style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 5),
                  const Text(
                    "Bienvenue sur votre logiciel de point de vente",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Height(value: 15),
        BlocConsumer<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardProvideCashier) {
              amount = state.cashier.payment;
              expense = state.cashier.expense;

              context.read<DashboardBloc>().add(DashboardInitOutofstock());
            } else if (state is DashboardLoadingCashier) {
              return const CustomCircBar();
            }

            return user.role == 'admin'
                ? Row(
                    children: [
                      DayliSummary(
                        color: Colors.green,
                        icon: const FaIcon(FontAwesomeIcons.moneyCheckDollar),
                        title: "Paiements reçus",
                        details: Convert.intToCurrency(amount),
                      ),
                      const Width(value: 15),
                      DayliSummary(
                        color: Colors.redAccent,
                        icon: const FaIcon(FontAwesomeIcons.moneyBillWave),
                        title: "Dépenses",
                        details: Convert.intToCurrency(expense),
                      ),
                      const Width(value: 15),
                      DayliSummary(
                        color: Colors.blue,
                        icon: const FaIcon(FontAwesomeIcons.cartShopping),
                        title: "Remboursements",
                        details: Convert.intToCurrency(refund),
                      ),
                    ],
                  )
                : Container();
          },
          listener: (context, state) {
            if (state is DashboardFailure) {
              showDialog(
                context: context,
                builder: (context) {
                  return SimpleDialog(contentPadding: const EdgeInsets.all(20), children: [Text(state.message)]);
                },
              );
            }
          },
        ),
        const Height(value: 15),
        const Expanded(child: Row(children: [OutOfStockSection(), Width(value: 15), LastSaleSection()])),
      ],
    );
  }
}
