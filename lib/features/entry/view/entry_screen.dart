import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/entry/view/bloc/entry_bloc.dart';
import 'package:mepov/features/entry/view/components/entry_create_form.dart';
import 'package:mepov/features/entry/view/components/entry_list_view.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key, required this.product});

  final Product product;

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  late Product product;

  List<Entry> entries = [];

  @override
  void initState() {
    super.initState();
    product = widget.product;
    context.read<EntryBloc>().add(EntryInit(product.id));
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [LargeTitle(text: "Information produit")],
              ),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LargeTitle(text: "Entrée de stock"),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) =>
                                EntryCreateForm(productId: product.id),
                          );
                        },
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
              BlocConsumer<EntryBloc, EntryState>(
                listener: (context, state) {
                  if (state is EntryProvideProduct) {
                    product = state.product;
                  }

                  if (state is EntryFail) {
                    showDialog(
                      context: context,
                      builder: (ctx) => ErrorDialog(content: state.message),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is EntryLoad) {
                    return CustomCircBar();
                  }

                  if (state is EntryProvideData) {
                    entries = state.entries;
                  }

                  return Expanded(
                    child: entries.isEmpty
                        ? TextNoDataFound()
                        : EntryListView(entries: entries),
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
