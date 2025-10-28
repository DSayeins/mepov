import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/features/_bloc/best_seller/best_seller_bloc.dart';
import 'package:mepov/features/dashboard/ui/bloc/dashboard_bloc.dart';
import 'package:mepov/features/_bloc/out_of_stock/out_of_stock_bloc.dart';
import 'package:mepov/features/dashboard/ui/components/best_seller_section.dart';
import 'package:mepov/features/dashboard/ui/components/dayli_summary.dart';
import 'package:mepov/features/dashboard/ui/components/out_of_stock_section.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(DashboardInitHimself());
    context.read<OutOfStockBloc>().add(OutOfStockInit());
    context.read<BestSellerBloc>().add(BestSellerInit());
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.simpleCurrency(
      locale: 'fr_NE',
      name: 'CFA',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${DateTime.now()}",
                style: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                "Bienvenue sur votre logiciel de point de vente",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 10),
        BlocConsumer<DashboardBloc, DashboardState>(
          builder: (context, state) {
            CashRegister? register;
            int count = 0;

            if (state is DashboardValue) {
              register = state.register;
              count = state.count;
            }

            return Row(
              children: [
                DayliSummary(
                  color: Colors.green,
                  icon: const FaIcon(FontAwesomeIcons.cashRegister),
                  title: "Caisse",
                  details:
                      formatter.format(register != null ? register.amount : 0),
                ),
                const SizedBox(width: 10),
                DayliSummary(
                  color: Colors.redAccent,
                  icon: const FaIcon(FontAwesomeIcons.moneyBillTransfer),
                  title: "Dépenses",
                  details:
                      formatter.format(register != null ? register.spent : 0),
                ),
                const SizedBox(width: 10),
                DayliSummary(
                  color: Colors.blue,
                  icon: const FaIcon(FontAwesomeIcons.boxesPacking),
                  title: "Article vendus",
                  details: "$count",
                ),
              ],
            );
          },
          listener: (context, state) {
            if (state is DashboardExceptionCatch) {
              showDialog(
                context: context,
                builder: (context) {
                  return SimpleDialog(
                    contentPadding: const EdgeInsets.all(20),
                    children: [
                      Text(state.message),
                    ],
                  );
                },
              );
            }
          },
        ),
        const SizedBox(height: 10),
        const Expanded(
          child: Row(
            children: [
              OutOfStockSection(),
              SizedBox(width: 10),
              BestSellerSection(),
            ],
          ),
        )
      ],
    );
  }
}
