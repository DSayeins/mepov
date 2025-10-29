import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/cash_register/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/cash_register/view/components/cashier_export_form.dart';
import 'package:mepov/features/cash_register/view/components/cashier_list_item.dart';

class CashierListSection extends StatefulWidget {
  const CashierListSection({super.key});

  @override
  State<CashierListSection> createState() => _CashierListSectionState();
}

class _CashierListSectionState extends State<CashierListSection> {
  List<Cashier> cashRegisters = [];

  @override
  void initState() {
    super.initState();
    context.read<CashierBloc>().add(CashierGetList());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        border: Border.fromBorderSide(BorderSide()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Caisses", style: Theme.of(context).textTheme.headlineSmall),
              IconButton(
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (context) => const CashierExportForm());
                },
                icon: const FaIcon(FontAwesomeIcons.fileExcel),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BlocConsumer<CashierBloc, CashierState>(
            builder: (context, state) {
              if (state is CashierLoad) {
                return const CustomCircBar();
              }

              if (state is CashierUpdated) {
                cashRegisters = state.cashiers;
              }

              return Expanded(
                child: cashRegisters.isEmpty
                    ? const TextNoDataFound()
                    : ListView.builder(
                        itemCount: cashRegisters.length,
                        itemBuilder: (context, index) {
                          final cashRegister = cashRegisters[index];
                          return Container(
                            decoration: const BoxDecoration(
                              border:
                                  Border.fromBorderSide(BorderSide(width: 2)),
                            ),
                            margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                            child: CashierListItem(
                              cashRegister: cashRegister,
                            ),
                          );
                        },
                      ),
              );
            },
            listener: (context, state) {
              if (state is CashierFail) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ));
              }
            },
          ),
        ],
      ),
    );
  }
}
