import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/exit/view/bloc/exit_bloc.dart';

class ExitCreateForm extends StatefulWidget {
  const ExitCreateForm({super.key, required this.product});

  final Product product;

  @override
  State<ExitCreateForm> createState() => _ExitCreateFormState();
}

class _ExitCreateFormState extends State<ExitCreateForm> {
  final quantityController = TextEditingController();
  final destinationController = TextEditingController();
  final formkey = GlobalKey<FormState>();

  Product get product => widget.product;
  bool process = false;

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
    destinationController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const LargeTitle(text: "Ajouter une quantité"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextFormField(
                  controller: quantityController,
                  title: "Quantité",
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value == '0') {
                      return AppText.equalToZero;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      final intvalue = Convert.toint(value);

                      if (intvalue > product.quantity) {
                        showDialog(
                          context: context,
                          builder: (ctx) => ErrorDialog(content: "La valeur saisie est supérieur à celle du stock"),
                        );

                        quantityController.text = product.quantity.toString();
                      }
                    }
                  },
                ),
                Height(),
                CustomTextFormField(
                  controller: destinationController,
                  title: "Destination",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<ExitBloc, ExitState>(
                  listener: (context, state) {
                    if (state is ExitSuccess) {
                      process = false;

                      quantityController.clear();
                      destinationController.clear();

                      ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: AppText.entryAdded));

                      context.read<ExitBloc>().add(ExitInit(product.id));
                      context.read<ExitBloc>().add(ExitRefreshProduct(product.id));

                      Navigator.pop(context);
                    } else if (state is ExitFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    if (state is ExitProcess) {
                      process = true;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final quantity = Convert.toint(quantityController.text);
                                final destination = destinationController.text;

                                context.read<ExitBloc>().add(
                                  ExitStore({
                                    'quantity': quantity,
                                    'destination': destination,
                                    'type': 'déstockage',
                                    'productId': product.id,
                                  }),
                                );
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: Icon(Icons.save),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
