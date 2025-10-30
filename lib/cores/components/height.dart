import 'package:flutter/material.dart';

class Height extends StatelessWidget {
  const Height({super.key, this.value = 10});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: value,
    );
  }
}
