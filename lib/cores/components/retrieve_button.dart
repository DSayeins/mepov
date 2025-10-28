import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class RetrieveButton extends StatelessWidget {
  const RetrieveButton({super.key, this.action});

  final void Function()? action;

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: action, icon: FaIcon(FontAwesomeIcons.minus));
  }
}
