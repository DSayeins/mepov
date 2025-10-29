import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/_shared/components/custom_circ_bar.dart';
import 'package:mepov/features/_shared/components/text_no_data_found.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_export_form.dart';
import 'package:mepov/features/cash_register/presentation/components/cash_register_list_item.dart';

class CashRegisterListSection extends StatefulWidget {
  const CashRegisterListSection({super.key});

  @override
  State<CashRegisterListSection> createState() =>
      _CashRegisterListSectionState();
}

class _CashRegisterListSectionState extends State<CashRegisterListSection> {
  List<Cashier> cashRegisters = [];

  @override
  void initState() {
    super.initState();
    context.read<CashRegisterBloc>().add(CashRegisterFetchListEvent());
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
                      builder: (context) => const CashRegisterExportForm());
                },
                icon: const FaIcon(FontAwesomeIcons.fileExcel),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BlocConsumer<CashRegisterBloc, CashRegisterState>(
            builder: (context, state) {
              if (state is CashRegisterLoad) {
                return const CustomCircBar();
              }

              if (state is CashRegisterUpdated) {
                cashRegisters = state.cashRegisters;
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
                            child: CashRegisterListItem(
                              cashRegister: cashRegister,
                            ),
                          );
                        },
                      ),
              );
            },
            listener: (context, state) {
              if (state is CashRegisterError) {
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
