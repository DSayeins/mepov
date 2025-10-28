import 'package:flutter/material.dart';

class CustomWarningDialog extends StatelessWidget {
  const CustomWarningDialog(
      {super.key, required this.contentName, this.action});

  final String contentName;
  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        Icons.warning,
        color: Colors.yellow,
      ),
      content: Text("Voulez-vous retirer $contentName du panier ?"),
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
