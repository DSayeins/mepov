import 'package:flutter/material.dart';
import 'package:mepov/cores/components/width.dart';

class CustomCheckbox extends StatefulWidget {
  const CustomCheckbox(
      {super.key,
      required this.label,
      required this.initialValue,
      required this.onChanged});

  final String label;
  final bool initialValue;
  final ValueChanged<bool> onChanged;

  @override
  State<CustomCheckbox> createState() => _CustomCheckboxState();
}

class _CustomCheckboxState extends State<CustomCheckbox> {
  late bool _isChecked;

  @override
  void initState() {
    _isChecked = widget.initialValue;
    super.initState();
  }

  void _toggle() {
    setState(() {
      _isChecked = !_isChecked;
    });

    widget.onChanged(_isChecked);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: Row(
        children: [
          Checkbox(
            value: _isChecked,
            onChanged: (value) => _toggle(),
          ),
          const Width(value: 5),
          Text(
            widget.label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
