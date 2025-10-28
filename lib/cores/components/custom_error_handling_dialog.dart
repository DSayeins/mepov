import 'package:flutter/material.dart';
import 'package:mepov/cores/components/height.dart';

class CustomErrorHandlingDialog extends StatelessWidget {
  const CustomErrorHandlingDialog({super.key, required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Une erreur est survenue",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Height(value: 10),
              Text(
                content,
                style: const TextStyle(fontSize: 13),
              ),
              const Height(value: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              )
            ],
          ),
        )
      ],
    );
  }
}
