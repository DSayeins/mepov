import 'package:flutter/material.dart';

class CustomDialog extends StatelessWidget {
  const CustomDialog({super.key, required this.contentName, this.action});

  final String contentName;
  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Text(contentName),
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
