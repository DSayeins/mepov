import 'package:flutter/material.dart';

class TextNoDataFound extends StatelessWidget {
  const TextNoDataFound({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text("Aucune donnée n'a été trouver."),
    );
  }
}
