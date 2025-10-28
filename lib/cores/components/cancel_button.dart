import 'package:flutter/material.dart';

class CancelButton extends StatelessWidget {
  const CancelButton({super.key, this.action});

  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: action, icon: const Icon(Icons.cancel));
  }
}
