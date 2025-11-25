import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/view/components/cashier_list_view.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key, required this.role});

  final String role;

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  List<Cashier> cashiers = [];
  @override
  void initState() {
    super.initState();
    context.read<CashierBloc>().add(CashierInit());
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LargeTitle(text: "Liste des caisses"),
              OutlinedButton.icon(
                onPressed: () {
                  context.read<CashierBloc>().add(CashierExportExcel(cashiers));
                },
                label: Text("Exporter vers excel"),
                icon: Icon(FontAwesomeIcons.fileExcel),
              ),
            ],
          ),
          Height(),
          Expanded(
            child: BlocConsumer<CashierBloc, CashierState>(
              listener: (context, state) {
                if (state is CashierFail) {
                  showDialog(
                    context: context,
                    builder: (ctx) => ErrorDialog(content: state.message),
                  );
                } else if (state is CashierExportSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.exportSuccess));
                }
              },
              builder: (context, state) {
                if (state is CashierLoad) {
                  return CustomCircBar();
                }

                if (state is CashierProvideData) {
                  cashiers = state.cashiers;
                }

                return cashiers.isEmpty ? TextNoDataFound() : CashierListView(cashiers: cashiers);
              },
            ),
          ),
        ],
      ),
    );
  }
}
