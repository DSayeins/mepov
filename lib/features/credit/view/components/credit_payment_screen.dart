import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/row_background.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/view/components/credit_payment_create_form.dart';

class CreditPaymentScreen extends StatefulWidget {
  const CreditPaymentScreen({super.key, required this.credit});

  final CreditData credit;

  @override
  State<CreditPaymentScreen> createState() => _CreditPaymentScreenState();
}

class _CreditPaymentScreenState extends State<CreditPaymentScreen> {
  late CreditData credit;

  List<Payment> payments = [];

  @override
  void initState() {
    super.initState();

    credit = widget.credit;
    context.read<CreditBloc>().add(CreditGetPayments(credit.id));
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
            children: [
              Row(children: [LargeTitle(text: "Crédit")]),
              Height(),
              BlocBuilder<CreditBloc, CreditState>(
                builder: (context, state) {
                  if (state is CreditProvidePayments) {
                    credit = state.credit;
                  }

                  Color color = Colors.teal.shade100;

                  if (credit.remain > 0) {
                    color = Colors.red.shade100;
                  }

                  return RowBackground(
                    color: color,
                    child: Row(
                      children: [
                        CustomCell(title: "Nom complet", value: credit.fullname),
                        CustomCell(title: "Téléphone", value: credit.phone),
                        CustomCell(title: "Montant brut", value: Convert.intToCurrency(credit.brut)),
                        CustomCell(title: "Réduction", value: Convert.intToCurrency(credit.discount)),
                        CustomCell(title: "Montant net", value: Convert.intToCurrency(credit.net)),
                        CustomCell(title: "Montant restant", value: Convert.intToCurrency(credit.remain)),
                        CustomCell(title: "Statut", value: credit.status),
                      ],
                    ),
                  );
                },
              ),

              Height(value: 50),

              Row(
                children: [
                  LargeTitle(text: "Liste des paiements"),
                  Spacer(),
                  OutlinedButton(
                    onPressed: credit.remain == 0
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (ctx) => CreditPaymentCreateForm(credit: credit),
                            );
                          },
                    child: Text("Ajouter"),
                  ),
                  Width(),
                  OutlinedButton(
                    onPressed: () {
                      context.read<CreditBloc>().add(CreditPaymentExportExcel(credit: credit, payments: payments));
                    },
                    child: Text("Exporter vers excel"),
                  ),
                ],
              ),

              Height(),

              Expanded(
                child: BlocConsumer<CreditBloc, CreditState>(
                  listener: (context, state) {
                    if (state is CreditExportPaymentSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.exportSuccess));
                    } else if (state is CreditSuccess) {
                      context.read<CreditBloc>().add(CreditInit());
                    }
                  },
                  builder: (context, state) {
                    if (state is CreditLoadPayment) {
                      return CustomCircBar();
                    } else if (state is CreditProvidePayments) {
                      payments = state.payments;
                    }
                    return payments.isEmpty
                        ? TextNoDataFound()
                        : ListView.builder(
                            itemBuilder: (ctx, index) {
                              final payment = payments[index];

                              return RowBackground(
                                margin: index > 0 ? 10 : 0,
                                color: Colors.blue.shade100,
                                child: Row(
                                  children: [
                                    CustomCell(title: "Methde", value: payment.method),
                                    CustomCell(title: "Montant", value: Convert.intToCurrency(payment.amount)),
                                  ],
                                ),
                              );
                            },
                            itemCount: payments.length,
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
