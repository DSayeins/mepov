import 'package:flutter/material.dart';

class MediumTitle extends StatelessWidget {
  const MediumTitle({
    super.key,
    required this.text,
    this.bold = false,
  });

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.headlineMedium,
    );
  }
}
