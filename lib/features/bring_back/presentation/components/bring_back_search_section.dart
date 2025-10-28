import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/_shared/components/custom_text_form_field.dart';
import 'package:mepov/features/bring_back/presentation/bloc/bring_back_bloc.dart';

class BringBackSearchSection extends StatefulWidget {
  const BringBackSearchSection({super.key});

  @override
  State<BringBackSearchSection> createState() => _BringBackSearchSectionState();
}

class _BringBackSearchSectionState extends State<BringBackSearchSection> {
  bool isDescription = false;
  String search = '';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 300,
            child: CustomTextFormField(
              title: "Recherche",
              onChanged: (value) {
                setState(() {
                  search = value;
                });
                context.read<BringBackBloc>().add(BringBackSearchEvent(value: search, isDescription: isDescription));
              },
            ),
          ),
          const SizedBox(width: 10),
          Checkbox(
            value: isDescription,
            onChanged: (value) {
              setState(() {
                isDescription = !isDescription;
              });

              context.read<BringBackBloc>().add(BringBackSearchEvent(value: search, isDescription: isDescription));
            },
          ),
          const Text("Recherche par description"),
        ],
      ),
    );
  }
}
