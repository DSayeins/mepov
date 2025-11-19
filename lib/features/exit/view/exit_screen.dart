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
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/exit/view/bloc/exit_bloc.dart';
import 'package:mepov/features/exit/view/components/exit_list_view.dart';

class ExitScreen extends StatefulWidget {
  const ExitScreen({super.key, required this.product});

  final Product product;

  @override
  State<ExitScreen> createState() => _ExitScreenState();
}

class _ExitScreenState extends State<ExitScreen> {
  List<Exit> exits = [];

  Product get product => widget.product;

  @override
  void initState() {
    super.initState();
    context.read<ExitBloc>().add(ExitInit(product.id));
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 900,
          height: 600,
          child: Column(
            children: [
              Row(children: [LargeTitle(text: "Information produit")]),
              Height(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.teal.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CustomCell(title: "Nom", value: product.name),
                    CustomCell(
                      title: "Quantité",
                      value: product.quantity.toString(),
                    ),
                    CustomCell(
                      title: "Prix",
                      value: Convert.intToCurrency(product.price),
                    ),
                  ],
                ),
              ),
              Height(value: 50),
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  LargeTitle(text: "Sorties"),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {},
                        label: Text("Ajouter"),
                        icon: Icon(Icons.add),
                      ),
                      Width(),
                      OutlinedButton.icon(
                        onPressed: () {},
                        label: Text("Vers excel"),
                        icon: Icon(FontAwesomeIcons.fileExcel),
                      ),
                    ],
                  ),
                ],
              ),
              Height(),
              BlocConsumer<ExitBloc, ExitState>(
                listener: (context, state) {
                  if (state is ExitSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      successSnackbar(message: AppText.exitDeleted),
                    );

                    context.read<ExitBloc>().add(ExitInit(product.id));
                  } else if (state is ExitFail) {
                    showDialog(
                      context: context,
                      builder: (ctx) => ErrorDialog(content: state.message),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is ExitLoad) {
                    return CustomCircBar();
                  } else if (state is ExitProvideData) {
                    exits = state.exits;
                  }

                  return Expanded(
                    child: exits.isEmpty
                        ? TextNoDataFound()
                        : ExitListView(exits: exits),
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
