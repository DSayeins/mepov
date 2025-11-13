import 'package:flutter/material.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';

class TransactionHistorySearchView extends StatefulWidget {
  const TransactionHistorySearchView({super.key});

  @override
  State<TransactionHistorySearchView> createState() =>
      _TransactionHistorySearchViewState();
}

class _TransactionHistorySearchViewState
    extends State<TransactionHistorySearchView> {
  final filters = ['aucun', 'espèce', 'crédit', 'remboursement'];

  final startController = TextEditingController();
  final endController = TextEditingController();

  String? selectedFilter;

  @override
  void initState() {
    super.initState();
    selectedFilter = filters.first;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 300,
          child: DropdownButtonFormField(
            initialValue: selectedFilter,
            decoration: customInputDecoration(label: "Filtrer par"),
            items: filters
                .map((value) => DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedFilter = value;
              });
            },
          ),
        ),
        Width(),
        SizedBox(
          width: 300,
          child: TextField(
            controller: startController,
            decoration: customInputDecoration(
              label: "Date de début",
              suffixIcon: IconButton(
                onPressed: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );

                  if (picked != null) {
                    setState(() {
                      startController.text = picked.toString().split(" ")[0];
                    });
                  }
                },
                icon: Icon(Icons.calendar_month),
              ),
            ),
            readOnly: true,
          ),
        ),
        Width(),
        SizedBox(
          width: 300,
          child: TextField(
            controller: endController,
            decoration: customInputDecoration(
              label: "Date de fin",
              suffixIcon: IconButton(
                onPressed: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );

                  if (picked != null) {
                    setState(() {
                      endController.text = picked.toString().split(" ")[0];
                    });
                  }
                },
                icon: Icon(Icons.calendar_month),
              ),
            ),
            readOnly: true,
          ),
        ),
      ],
    );
  }
}
