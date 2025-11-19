import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/features/entry/view/bloc/entry_bloc.dart';

class EntryListView extends StatelessWidget {
  const EntryListView({super.key, required this.entries});

  final List<Entry> entries;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];

        return Container(
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.teal.shade100,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomCell(title: "Quantité", value: "${entry.quantity}"),
              CustomCell(title: "Origine", value: entry.origin),
              CustomCell(title: "Type", value: entry.type),
              CustomCell(title: "Date", value: entry.date.toString()),
              IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => QuestionDialog(
                      question:
                          "Voulez supprimez l'entrée du (${entry.date}) ?",
                      action: () {
                        context.read<EntryBloc>().add(EntryDelete(entry.id));
                      },
                    ),
                  );
                },
                icon: Icon(Icons.delete, color: Colors.red),
              )
            ],
          ),
        );
      },
    );
  }
}
