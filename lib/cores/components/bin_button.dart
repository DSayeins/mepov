import 'package:flutter/material.dart';

class BinButton extends StatelessWidget {
  const BinButton({super.key, this.action});

  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: action, icon: const Icon(Icons.delete));
  }
}
