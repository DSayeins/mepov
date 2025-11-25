import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';

class CashierPaymentScreen extends StatefulWidget {
  const CashierPaymentScreen({super.key, required this.cashier});

  final Cashier cashier;

  @override
  State<CashierPaymentScreen> createState() => _CashierPaymentScreenState();
}

class _CashierPaymentScreenState extends State<CashierPaymentScreen> {
  late Cashier cashier;

  List<Payment> payments = [];

  @override
  void initState() {
    super.initState();

    cashier = widget.cashier;
    context.read<CashierBloc>().add(CashierGetPayments(cashier.id));
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 1024,
          height: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LargeTitle(text: "Caisse"),
              Height(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.teal.shade100, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    CustomCell(title: "Numéro", value: cashier.number),
                    CustomCell(title: "Montant", value: Convert.intToCurrency(cashier.payment)),
                    CustomCell(title: "Dépense", value: Convert.intToCurrency(cashier.expense)),
                    CustomCell(title: "Remboursement", value: Convert.intToCurrency(cashier.refund)),
                    CustomCell(title: "Total", value: Convert.intToCurrency(cashier.total)),
                    CustomCell(title: "Date", value: Convert.dateToString(cashier.date)),
                  ],
                ),
              ),

              Height(value: 50),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LargeTitle(text: "Liste des paiements"),
                  OutlinedButton.icon(
                    onPressed: () {
                      context.read<CashierBloc>().add(CashierPaymentExportExcel(cashier, payments));
                    },
                    label: Text("Exporter vers excel"),
                  ),
                ],
              ),
              Height(),
              Expanded(
                child: BlocConsumer<CashierBloc, CashierState>(
                  listener: (context, state) {
                    if (state is CashierExportPaymentSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.exportSuccess));
                    }
                  },
                  builder: (context, state) {
                    if (state is CashierLoadPayment) {
                      return CustomCircBar();
                    } else if (state is CashierProvidePayment) {
                      payments = state.payments;
                    }

                    return payments.isEmpty
                        ? TextNoDataFound()
                        : ListView.builder(
                            itemCount: payments.length,
                            itemBuilder: (context, index) {
                              final payment = payments[index];

                              return Container(
                                padding: const EdgeInsets.all(12),
                                margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    CustomCell(title: "Methode", value: payment.method),
                                    CustomCell(title: "Montant", value: Convert.intToCurrency(payment.amount)),
                                  ],
                                ),
                              );
                            },
                          );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
