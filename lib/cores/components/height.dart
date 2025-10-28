import 'package:flutter/material.dart';

class Height extends StatelessWidget {
  const Height({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: value,
    );
  }
}
