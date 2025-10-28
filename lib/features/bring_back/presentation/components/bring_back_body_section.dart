import 'package:flutter/material.dart';
import 'package:mepov/features/bring_back/presentation/components/bring_back_add_form.dart';
import 'package:mepov/features/bring_back/presentation/components/bring_back_list_section.dart';

class BringBackBodySection extends StatelessWidget {
  const BringBackBodySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // border: Border.fromBorderSide(BorderSide()),
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Liste des retours", style: Theme.of(context).textTheme.headlineSmall),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return const BringBackAddForm();
                          },
                        );
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 10),
            const BringBackListSection(),
          ],
        ),
      ),
    );
  }
}
