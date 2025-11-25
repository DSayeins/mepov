import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';

class MovementListView extends StatelessWidget {
  const MovementListView({super.key, required this.movements, required this.user});

  final List<Movement> movements;
  final User user;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: movements.length,
      itemBuilder: (context, index) {
        final movement = movements[index];
        Color? color;

        if (movement.type == 'sortie') {
          color = Colors.red.shade100;
        } else {
          color = Colors.teal.shade100;
        }

        return Container(
          padding: const EdgeInsets.all(10),
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomCell(title: "Type", value: movement.type),
              CustomCell(title: "Quantité", value: "${movement.quantity}"),
              CustomCell(title: "Origine", value: movement.origin),
              CustomCell(title: "Destination", value: movement.destination),
              CustomCell(title: "Description", value: movement.description),
              CustomCell(title: "Date", value: movement.date.toString()),
              user.role != 'admin'
                  ? Container()
                  : IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => QuestionDialog(
                            question: "Voulez supprimez la sortie du (${movement.date}) ?",
                            action: () {
                              context.read<MovementBloc>().add(MovementDelete(movement.id));
                            },
                          ),
                        );
                      },
                      icon: Icon(Icons.delete, color: Colors.red),
                    ),
            ],
          ),
        );
      },
    );
  }
}
