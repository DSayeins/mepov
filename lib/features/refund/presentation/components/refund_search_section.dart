import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_text_form_field.dart';
import 'package:mepov/features/refund/presentation/bloc/refund_bloc.dart';

class RefundSearchSection extends StatefulWidget {
  const RefundSearchSection({super.key});

  @override
  State<RefundSearchSection> createState() => _RefundSearchSectionState();
}

class _RefundSearchSectionState extends State<RefundSearchSection> {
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
                context.read<RefundBloc>().add(RefundSearchEvent(
                    value: search, isDescription: isDescription));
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

              context.read<RefundBloc>().add(RefundSearchEvent(
                  value: search, isDescription: isDescription));
            },
          ),
          const Text("Recherche par description"),
        ],
      ),
    );
  }
}
