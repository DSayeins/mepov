import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/constantes/validators.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';

class CustomerEditForm extends StatefulWidget {
  const CustomerEditForm({super.key, required this.customer});

  final Customer customer;

  @override
  State<CustomerEditForm> createState() => _CustomerEditFormState();
}

class _CustomerEditFormState extends State<CustomerEditForm> {
  final formKey = GlobalKey<FormState>();

  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final cityController = TextEditingController();
  final phoneController = TextEditingController();

  bool process = false;

  Customer get customer => widget.customer;

  @override
  void initState() {
    super.initState();

    firstnameController.text = customer.firstname;
    lastnameController.text = customer.lastname;
    cityController.text = customer.city;
    phoneController.text = customer.phone;
  }

  @override
  void dispose() {
    super.dispose();

    firstnameController.dispose();
    lastnameController.dispose();
    cityController.dispose();
    phoneController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: LargeTitle(text: "Modifier une fiche"),
      contentPadding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: firstnameController,
                  decoration: customInputDecoration(label: "Nom"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value.length < 3) {
                      return AppText.toShort;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: lastnameController,
                  decoration: customInputDecoration(label: "Prénom"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value.length < 3) {
                      return AppText.toShort;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: cityController,
                  decoration: customInputDecoration(label: "Quartier"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (value.length < 3) {
                      return AppText.toShort;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: phoneController,
                  decoration: customInputDecoration(label: "Téléphone"),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r"^[0-9+\s]+"))],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    if (!Validators.isPhoneNumber(value)) {
                      return AppText.invalidPhoneNumber;
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<CustomerBloc, CustomerState>(
                  listener: (context, state) {
                    if (state is CustomerProcess) {
                      process = true;
                    }

                    if (state is CustomerSuccess) {
                      process = false;

                      firstnameController.clear();
                      lastnameController.clear();
                      cityController.clear();
                      phoneController.clear();

                      context.read<CustomerBloc>().add(CustomerInit());
                      Navigator.pop(context);
                    }

                    if (state is CustomerFail) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formKey.currentState!.validate()) {
                                final firstname = firstnameController.text;
                                final lastname = lastnameController.text;
                                final city = cityController.text;
                                final phone = phoneController.text;

                                context.read<CustomerBloc>().add(
                                  CustomerUpdate(
                                    customer.copyWith(
                                      firstname: firstname,
                                      lastname: lastname,
                                      city: city,
                                      phone: phone,
                                    ),
                                  ),
                                );
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
                      icon: Icon(Icons.save),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
