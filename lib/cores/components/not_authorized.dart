import 'package:flutter/material.dart';
import 'package:mepov/cores/components/small_title.dart';

class NotAuthorized extends StatelessWidget {
  const NotAuthorized({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: SmallTitle(text: "Vous n'etes pas authoriser."));
  }
}
