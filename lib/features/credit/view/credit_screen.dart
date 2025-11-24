import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/view/components/credit_payment_screen.dart';

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> {
  List<CreditData> credits = [];

  @override
  void initState() {
    super.initState();

    context.read<CreditBloc>().add(CreditInit());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Background(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LargeTitle(text: "Liste des crédits"),
              OutlinedButton(
                onPressed: () {
                  context.read<CreditBloc>().add(CreditExportExcel(credits));
                },
                child: Text("Exporter vers excel"),
              ),
            ],
          ),
        ),
        Height(),
        Expanded(
          child: Background(
            child: BlocConsumer<CreditBloc, CreditState>(
              listener: (context, state) {
                if (state is CreditExportSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.exportSuccess));
                } else if (state is CreditFail) {
                  showDialog(
                    context: context,
                    builder: (ctx) => ErrorDialog(content: state.message),
                  );
                }
              },
              builder: (context, state) {
                if (state is CreditLoad) {
                  return CustomCircBar();
                } else if (state is CreditProvideData) {
                  credits = state.credits;
                }

                return credits.isEmpty
                    ? TextNoDataFound()
                    : ListView.builder(
                        itemBuilder: (context, index) {
                          final credit = credits[index];

                          Color? color;

                          if (credit.remain > 0) {
                            color = Colors.red.shade100;
                          } else {
                            color = Colors.teal.shade100;
                          }

                          return Container(
                            padding: const EdgeInsets.all(12),
                            margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
                            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                CustomCell(title: "Nom complet", value: credit.fullname),
                                CustomCell(title: "Téléphone", value: credit.phone),
                                CustomCell(title: "Montant brut", value: Convert.intToCurrency(credit.brut)),
                                CustomCell(title: "Réduction", value: Convert.intToCurrency(credit.discount)),
                                CustomCell(title: "Montant net", value: Convert.intToCurrency(credit.net)),
                                CustomCell(title: "Montant restant", value: Convert.intToCurrency(credit.remain)),
                                CustomCell(title: "Statut", value: credit.status),

                                PopupMenuButton(
                                  itemBuilder: (ctx) {
                                    return [
                                      PopupMenuItem(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (ctx) => CreditPaymentScreen(credit: credit),
                                          );
                                        },
                                        child: Text("Paiement"),
                                      ),
                                    ];
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        itemCount: credits.length,
                      );
              },
            ),
          ),
        ),
      ],
    );
  }
}
