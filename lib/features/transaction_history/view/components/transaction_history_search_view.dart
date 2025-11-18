import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';

class TransactionHistorySearchView extends StatefulWidget {
  const TransactionHistorySearchView({super.key});

  @override
  State<TransactionHistorySearchView> createState() =>
      _TransactionHistorySearchViewState();
}

class _TransactionHistorySearchViewState
    extends State<TransactionHistorySearchView> {
  final filters = ['aucun', 'dépense', 'crédit', 'remboursement', 'vente'];

  final dateController = TextEditingController();

  String? selectedFilter;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();

    selectedFilter = filters.first;
  }

  Future<void> _selectedDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        dateController.text = picked.toString().split(" ")[0];
      });

      if (!context.mounted) return;

      context
          .read<TransactionHistoryBloc>()
          .add(TransactionHistoryFilterByDate(selectedDate));
    }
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
              if (value != null) {
                context
                    .read<TransactionHistoryBloc>()
                    .add(TransactionHistoryFilterByType(value));
              }
            },
          ),
        ),
        Width(),
        SizedBox(
          width: 300,
          child: TextField(
            controller: dateController,
            onChanged: (value) {},
            decoration: customInputDecoration(
              label: "Par date",
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      context
                          .read<TransactionHistoryBloc>()
                          .add(TransactionHistoryFilterByDate(null));

                      dateController.text = '';
                    },
                    icon: Icon(Icons.cancel),
                  ),
                  IconButton(
                    onPressed: () {
                      _selectedDate(context);
                    },
                    icon: Icon(Icons.calendar_month),
                  ),
                ],
              ),
            ),
            readOnly: true,
          ),
        ),
      ],
    );
  }
}
