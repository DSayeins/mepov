import 'package:flutter/material.dart';

class QuestionDialog extends StatelessWidget {
  const QuestionDialog({super.key, required this.question, this.action});

  final String question;
  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: SizedBox(
        width: 350,
        child: Text(
          question,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: action,
          child: const Text("Oui"),
        ),
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text("Non"),
        )
      ],
    );
  }
}
