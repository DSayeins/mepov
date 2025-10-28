import 'package:flutter/material.dart';

class SmallTitle extends StatelessWidget {
  const SmallTitle({super.key, required this.text, this.bold = false});
  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: bold ? FontWeight.bold : null,
      ),
    );
  }
}
