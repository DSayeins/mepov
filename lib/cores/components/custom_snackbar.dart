import 'package:flutter/material.dart';

SnackBar customSnackbar({required String content, String theme = 'success'}) {
  return SnackBar(
    backgroundColor: theme == 'success' ? Colors.green : Colors.red,
    content: Text(
      content,
      style: TextStyle(color: Colors.white),
    ),
  );
}
