import 'package:flutter/material.dart';

class RowBackground extends StatelessWidget {
  const RowBackground({super.key, this.child, this.color, this.margin = 0});

  final Widget? child;
  final Color? color;
  final double margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: EdgeInsets.only(top: margin),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: child,
    );
  }
}
