import 'package:flutter/material.dart';

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.action});

  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: action,
      icon: const Icon(Icons.add),
    );
  }
}
