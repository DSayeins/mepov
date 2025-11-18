import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/components/width.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/customer/view/components/customer_edit_form.dart';

class CustomerListView extends StatelessWidget {
  const CustomerListView({super.key, required this.customers});

  final List<Customer> customers;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];

        return Container(
          padding: const EdgeInsets.all(12),
          margin: EdgeInsets.only(top: index > 0 ? 10 : 0),
          decoration: BoxDecoration(
            border: Border.all(),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CustomCell(title: "Nom", value: customer.firstname),
              CustomCell(title: "Prénom", value: customer.lastname),
              CustomCell(title: "Quartier", value: customer.city),
              CustomCell(title: "Telephone", value: customer.phone),
              PopupMenuButton(
                itemBuilder: (context) {
                  return [
                    PopupMenuItem(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) =>
                              CustomerEditForm(customer: customer),
                        );
                      },
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          Width(),
                          Text("Modifier"),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => QuestionDialog(
                            question:
                                "Voulez-vous supprimer la fiche de ${customer.fullname} ?",
                            action: () {
                              context
                                  .read<CustomerBloc>()
                                  .add(CustomerDelete(customer.id));
                            },
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Icon(Icons.delete),
                          Width(),
                          Text("Supprimer"),
                        ],
                      ),
                    )
                  ];
                },
              )
            ],
          ),
        );
      },
    );
  }
}
