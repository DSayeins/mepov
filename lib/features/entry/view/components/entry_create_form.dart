import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/features/entry/view/bloc/entry_bloc.dart';

class EntryCreateForm extends StatefulWidget {
  const EntryCreateForm({super.key, required this.productId});

  final int productId;

  @override
  State<EntryCreateForm> createState() => _EntryCreateFormState();
}

class _EntryCreateFormState extends State<EntryCreateForm> {
  final quantityController = TextEditingController();
  final originController = TextEditingController();
  final formkey = GlobalKey<FormState>();

  int get productId => widget.productId;
  bool process = false;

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
                ),
                Height(),
                CustomTextFormField(
                  controller: originController,
                  title: "Origine",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<EntryBloc, EntryState>(
                  listener: (context, state) {
                    if (state is EntrySuccess) {
                      process = false;

                      quantityController.clear();
                      originController.clear();

                      ScaffoldMessenger.of(context).showSnackBar(
                        successSnackbar(message: AppText.entryAdded),
                      );

                      context.read<EntryBloc>().add(EntryInit(productId));
                      context.read<EntryBloc>().add(
                        EntryRefreshProduct(productId),
                      );

                      Navigator.pop(context);
                    } else if (state is EntryFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    if (state is EntryProcess) {
                      process = true;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final quantity = Convert.toint(
                                  quantityController.text,
                                );
                                final origin = originController.text;

                                context.read<EntryBloc>().add(
                                  EntryStore({
                                    'quantity': quantity,
                                    'origin': origin,
                                    'type': 'stockage',
                                    'productId': productId,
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
