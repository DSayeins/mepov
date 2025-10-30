import 'package:flutter/material.dart';

class Height extends StatelessWidget {
  const Height({super.key, this.value = 15});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: value);
  }
}
