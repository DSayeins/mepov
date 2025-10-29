import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/presentation/components/spent_form_add.dart';
import 'package:mepov/features/expense/presentation/components/spent_list_section.dart';

class SpentBody extends StatefulWidget {
  const SpentBody({super.key});

  @override
  State<SpentBody> createState() => _SpentBodyState();
}

class _SpentBodyState extends State<SpentBody> {
  @override
  void initState() {
    context.read<ExpenseBloc>().add(ExpenseGetAllEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Liste des dépenses",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return const SpentFormAdd();
                          },
                        );
                      },
                      icon: const Icon(Icons.add),
                    ),
                    IconButton(
                      onPressed: () {
                        context.read<ExpenseBloc>().add(ExpenseExportEvent());
                      },
                      icon: const FaIcon(FontAwesomeIcons.fileExcel),
                    )
                  ],
                )
              ],
            ),
            const SizedBox(height: 20),
            const SpentListSection(),
          ],
        ),
      ),
    );
  }
}
