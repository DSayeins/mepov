import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/success_snackbar.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
import 'package:mepov/features/movement/view/components/movement_action_form.dart';
import 'package:mepov/features/movement/view/components/movement_list_view.dart';

class MovementScreen extends StatefulWidget {
  const MovementScreen({super.key, required this.product, required this.user});

  final Product product;
  final User user;

  @override
  State<MovementScreen> createState() => _MovementScreenState();
}

class _MovementScreenState extends State<MovementScreen> {
  List<Movement> movements = [];

  late Product product;

  User get user => widget.user;

  @override
  void initState() {
    super.initState();
    product = widget.product;
    context.read<MovementBloc>().add(MovementInit(product.id));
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
              Row(children: [LargeTitle(text: "Information produit")]),
              Height(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.teal.shade200, borderRadius: BorderRadius.circular(12)),
                child: BlocBuilder<MovementBloc, MovementState>(
                  builder: (context, state) {
                    if (state is MovementProvideData) {
                      product = state.product;
                    }

                    return Row(
                      children: [
                        CustomCell(title: "Nom", value: product.name),
                        CustomCell(title: "Quantité", value: product.quantity.toString()),
                        CustomCell(title: "Prix", value: Convert.intToCurrency(product.price)),
                      ],
                    );
                  },
                ),
              ),
              Height(value: 50),
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  LargeTitle(text: "Mouvement de stock"),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => MovementActionForm(product: product),
                          );
                        },
                        label: Text("Ajouter"),
                        icon: Icon(Icons.add),
                      ),
                      Width(),
                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<MovementBloc>().add(MovementExportExcel(product, movements));
                        },
                        label: Text("Vers excel"),
                        icon: Icon(FontAwesomeIcons.fileExcel),
                      ),
                    ],
                  ),
                ],
              ),
              Height(),
              BlocConsumer<MovementBloc, MovementState>(
                listener: (context, state) {
                  if (state is MovementFail) {
                    showDialog(
                      context: context,
                      builder: (ctx) => ErrorDialog(content: state.message),
                    );
                  } else if (state is MovementExportSuccess) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(successSnackbar(message: "Fichier excel créé dans le dossier document."));
                  }
                },
                builder: (context, state) {
                  if (state is MovementLoad) {
                    return CustomCircBar();
                  } else if (state is MovementProvideData) {
                    movements = state.movements;
                  }

                  return Expanded(
                    child: movements.isEmpty ? TextNoDataFound() : MovementListView(user: user, movements: movements),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
