import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/features/_shared/components/cancel_button.dart';
import 'package:mepov/features/_shared/components/width.dart';
import 'package:mepov/features/sale/home/presentation/bloc/sale_bloc.dart';

class SaleSearchForm extends StatefulWidget {
  const SaleSearchForm({super.key});

  @override
  State<SaleSearchForm> createState() => _SaleSearchFormState();
}

class _SaleSearchFormState extends State<SaleSearchForm> {
  bool cValue = false;
  String search = "";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          SizedBox(
            width: 300,
            child: TextField(
              decoration: customInputDecoration(
                label: "Recherche",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: CancelButton(
                  action: () {},
                ),
              ),
              onChanged: (value) {
                setState(() {
                  search = value;
                });

                context.read<SaleBloc>().add(SaleSearchEvent(value: value, isCode: cValue));
              },
            ),
          ),
          const Width(value: 10),
          Checkbox(
            value: cValue,
            onChanged: (value) {
              setState(() {
                cValue = !cValue;
                context.read<SaleBloc>().add(SaleSearchEvent(value: search, isCode: cValue));
              });
            },
          ),
          const Text("Recherche par code")
        ],
      ),
    );
  }
}
