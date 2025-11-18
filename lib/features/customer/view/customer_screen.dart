import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/custom_snackbar.dart';
import 'package:mepov/cores/components/error_dialog.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/customer/view/components/customer_create_form.dart';
import 'package:mepov/features/customer/view/components/customer_list_view.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  List<Customer> customers = [];

  @override
  void initState() {
    super.initState();

    context.read<CustomerBloc>().add(CustomerInit());
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 900,
          height: 600,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LargeTitle(text: "Liste des clients"),
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => CustomerCreateForm(),
                      );
                    },
                    label: Text("Ajouter"),
                    icon: Icon(Icons.add),
                  ),
                ],
              ),
              Height(value: 30),
              Expanded(
                child: BlocConsumer<CustomerBloc, CustomerState>(
                  listener: (context, state) {
                    if (state is CustomerFail) {
                      showDialog(
                        context: context,
                        builder: (ctx) => ErrorDialog(content: state.message),
                      );
                    }

                    if (state is CustomerDeleted) {
                      context.read<CustomerBloc>().add(CustomerInit());

                      ScaffoldMessenger.of(context).showSnackBar(
                        customSnackbar(content: "Votre fiche a été supprimer."),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is CustomerProvideData) {
                      customers = state.customers;
                    }

                    if (state is CustomerLoad) {
                      return CustomCircBar();
                    }

                    return customers.isEmpty
                        ? TextNoDataFound()
                        : CustomerListView(customers: customers);
                  },
                ),
              )
            ],
          ),
        )
      ],
    );
  }
}
