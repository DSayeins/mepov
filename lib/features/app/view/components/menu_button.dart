import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
    this.isSelected = false,
  });

  final IconData icon;
  final String title;
  final Function()? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: isSelected ? Colors.teal : null,
      iconColor: isSelected ? Colors.white : Colors.teal,
      textColor: isSelected ? Colors.white : null,
      leading: FaIcon(
        icon,
      ),
      title: Text(title),
      onTap: onTap,
    );
  }
}
