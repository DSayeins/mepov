import 'package:flutter/material.dart';
import 'package:mepov/cores/components/height.dart';

class ErrorDialog extends StatelessWidget {
  const ErrorDialog({super.key, required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      backgroundColor: Colors.red,
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Une erreur est survenue",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const Height(),
              Text(
                content,
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
              const Height(value: 20),
              Align(
                alignment: Alignment.bottomRight,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK"),
                ),
              )
            ],
          ),
        )
      ],
    );
  }
}
