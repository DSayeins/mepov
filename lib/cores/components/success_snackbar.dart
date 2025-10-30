import 'package:flutter/material.dart';
import 'package:mepov/cores/components/width.dart';

SnackBar successSnackbar({required String message}) {
  return SnackBar(
    backgroundColor: Colors.green,
    content: Row(
      children: [
        Icon(Icons.verified, color: Colors.white),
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
