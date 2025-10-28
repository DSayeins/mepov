import 'package:flutter/material.dart';
import 'package:mepov/cores/components/width.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.trigger,
    required this.title,
    this.processing = false,
  });

  final void Function()? trigger;
  final String title;
  final bool processing;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: trigger,
      color: Colors.teal.shade300,
      hoverColor: Colors.teal,
      minWidth: 210,
      textColor: Colors.white,
      disabledColor: Colors.teal.shade300,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            processing ? CircularProgressIndicator() : Container(),
            Width(value: !processing ? 0 : 10),
            Text(
              title,
              style: const TextStyle(fontSize: 18),
            )
          ],
        ),
      ),
    );
  }
}
