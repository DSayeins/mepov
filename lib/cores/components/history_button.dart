import 'package:flutter/material.dart';

class HistoryButton extends StatelessWidget {
  const HistoryButton({super.key, this.action});

  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: action, icon: const Icon(Icons.history));
  }
}
