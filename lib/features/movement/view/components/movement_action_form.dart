import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

class MovementActionForm extends StatefulWidget {
  const MovementActionForm({super.key, required this.product});

  final Product product;

  @override
  State<MovementActionForm> createState() => _MovementActionFormState();
}

class _MovementActionFormState extends State<MovementActionForm> {
  final quantityController = TextEditingController();
  final originController = TextEditingController();
  final destinationController = TextEditingController();
  final descriptionController = TextEditingController();
  final formkey = GlobalKey<FormState>();

  final types = ['entrée', 'sortie'];
  final locations = ['boutique', 'magasin', 'falabi', 'royal article'];

  late String selectedType;
  late Product product;
  late bool process;

  @override
  void initState() {
    super.initState();

    process = false;
    selectedType = types.first;
    product = widget.product;

    destinationController.text = locations.first;
  }

  @override
  void dispose() {
    super.dispose();
    quantityController.dispose();
    destinationController.dispose();
    originController.dispose();
    descriptionController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const LargeTitle(text: "Ajouter un mouvement"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField(
                  initialValue: selectedType,
                  decoration: customInputDecoration(label: 'Type de mouvement'),
                  items: types.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedType = value!;
                    });

                    if (value == 'entrée') {
                      destinationController.text = 'boutique';
                      originController.text = '';
                    } else {
                      originController.text = 'boutique';
                      destinationController.text = '';
                    }
                  },
                ),
                Height(),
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

                      if (intvalue > product.quantity && selectedType == 'sortie') {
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
                  controller: originController,
                  readOnly: selectedType == 'sortie',
                  title: "Origine",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }
                    if (value == 'boutique' && selectedType == 'entrée') {
                      return "Impossible de definir origine et destination sur boutique.";
                    }

                    if (!locations.contains(value)) {
                      return "Origine indisponible";
                    }

                    return null;
                  },
                ),
                Height(),
                CustomTextFormField(
                  controller: destinationController,
                  readOnly: selectedType == 'entrée',
                  title: "Destination",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value == 'boutique' && selectedType == 'sortie') {
                      return "Impossible de definir origine et destination sur boutique.";
                    }

                    if (!locations.contains(value)) {
                      return "Destination indisponible";
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<MovementBloc, MovementState>(
                  listener: (context, state) {
                    if (state is MovementSuccess) {
                      process = false;

                      quantityController.clear();
                      destinationController.clear();

                      context.read<MovementBloc>().add(MovementInit(product.id));
                      context.read<ProductBloc>().add(ProductInit());

                      ScaffoldMessenger.of(context).showSnackBar(successSnackbar(message: "Mouvement de stock ajouté"));

                      Navigator.pop(context);
                    } else if (state is MovementFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    if (state is MovementProcess) {
                      process = true;
                    }

                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final quantity = Convert.toint(quantityController.text);
                                final destination = destinationController.text;
                                final origin = originController.text;

                                context.read<MovementBloc>().add(
                                  MovementStore({
                                    'quantity': quantity,
                                    'destination': destination,
                                    'origin': origin,
                                    'description': selectedType == 'entrée' ? 'stockage' : 'déstockage',
                                    'type': selectedType,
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
