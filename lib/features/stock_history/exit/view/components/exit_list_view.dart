import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/features/stock_history/exit/view/bloc/exit_bloc.dart';

class ExitListView extends StatelessWidget {
  const ExitListView({super.key, required this.exits});

  final List<Exit> exits;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: exits.length,
      itemBuilder: (context, index) {
        final exit = exits[index];

        return Container(
          padding: const EdgeInsets.all(10),
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          decoration: BoxDecoration(border: Border.all()),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomCell(title: "Quantité", value: "${exit.quantity}"),
              CustomCell(title: "Type", value: exit.type),
              CustomCell(title: "Destination", value: exit.destination),
              CustomCell(title: "Date", value: exit.date.toString()),
              IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => QuestionDialog(
                      question:
                          "Voulez supprimez la sortie du (${exit.date}) ?",
                      action: () {
                        context.read<ExitBloc>().add(ExitDelete(exit.id));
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
