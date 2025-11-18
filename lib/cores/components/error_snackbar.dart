import 'package:flutter/material.dart';
import 'package:mepov/cores/components/width.dart';

SnackBar errorSnackbar({required String message}) {
  return SnackBar(
    backgroundColor: Colors.red,
    content: Row(
      children: [
        Icon(Icons.error, color: Colors.white),
        Width(),
        Text(
          message,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        )
      ],
    ),
  );
}
