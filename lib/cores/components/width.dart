import 'package:flutter/material.dart';

class Width extends StatelessWidget {
  const Width({super.key, this.value = 10});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: value);
  }
}
