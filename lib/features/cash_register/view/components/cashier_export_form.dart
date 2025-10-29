import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_checkbox.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/constantes/validators.dart';
import 'package:mepov/features/cash_register/view/bloc/cashier_bloc.dart';

class CashierExportForm extends StatefulWidget {
  const CashierExportForm({super.key});

  @override
  State<CashierExportForm> createState() => _CashierExportFormState();
}

class _CashierExportFormState extends State<CashierExportForm> {
  final key = GlobalKey<FormState>();

  final startController = TextEditingController();
  final endController = TextEditingController();

  double formLineHeightValue = 10;
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LargeTitle(text: "Formulaire excel"),
              const Height(value: 5),
              const MediumTitle(text: "Definissez un intervalle de date"),
              const Height(value: 10),
              Form(
                key: key,
                child: Column(
                  children: [
                    TextFormField(
                      controller: startController,
                      decoration: customInputDecoration(label: "Début"),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (!Validators.matchDate(value)) {
                            return "ex: 01/01/2001";
                          }

                          try {
                            Convert.fromStringToDate(value);
                          } catch (e) {
                            return "La date saisie est invalide.";
                          }
                        }

                        return null;
                      },
                    ),
                    Height(value: formLineHeightValue),
                    TextFormField(
                      controller: endController,
                      decoration: customInputDecoration(label: "Fin"),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (!Validators.matchDate(value)) {
                            return "ex: 01/01/2001";
                          }

                          try {
                            Convert.fromStringToDate(value);
                          } catch (e) {
                            return "La date saisie est invalide.";
                          }
                        }

                        return null;
                      },
                    ),
                    Height(value: formLineHeightValue),
                    CustomCheckbox(
                      label: "Maximum de details",
                      initialValue: true,
                      onChanged: (value) {
                        setState(() {
                          isChecked = value;
                        });
                      },
                    ),
                    Height(value: formLineHeightValue),
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              if (key.currentState!.validate()) {
                                final start = startController.text.isEmpty
                                    ? null
                                    : Convert.fromStringToDate(
                                        startController.text);
                                final end = endController.text.isEmpty
                                    ? null
                                    : Convert.fromStringToDate(
                                        endController.text);

                                context.read<CashierBloc>().add(
                                    CashierExportExcel(start, end, isChecked));
                              }
                            },
                            child: const Text("Exporter"),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
