import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';

class UserCreateForm extends StatefulWidget {
  const UserCreateForm({super.key});

  @override
  State<UserCreateForm> createState() => _UserCreateFormState();
}

class _UserCreateFormState extends State<UserCreateForm> {
  final formkey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final roleController = TextEditingController();

  bool process = false;
  bool visible = false;

  @override
  void dispose() {
    super.dispose();

    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    roleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(20),
      title: LargeTitle(text: "Créer un utilisateur"),
      children: [
        SizedBox(
          width: 400,
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: customInputDecoration(label: "Nom"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: usernameController,
                  decoration: customInputDecoration(label: "Nom d'utilisateur"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: passwordController,
                  obscureText: !visible,
                  decoration: customInputDecoration(
                    label: "Mot de passe",
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          visible = !visible;
                        });
                      },
                      icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                TextFormField(
                  controller: roleController,
                  decoration: customInputDecoration(label: "Role"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppText.emptyField;
                    }

                    return null;
                  },
                ),
                Height(),
                BlocConsumer<UserBloc, UserState>(
                  listener: (context, state) {
                    if (state is UserSuccess) {
                      process = false;

                      nameController.clear();
                      usernameController.clear();
                      passwordController.clear();
                      roleController.clear();

                      context.read<UserBloc>().add(UserInit());
                    } else if (state is UserFailure) {
                      process = false;
                    }
                  },
                  builder: (context, state) {
                    if (state is UserProcess) {
                      process = true;
                    }
                    return FilledButton.icon(
                      onPressed: process
                          ? null
                          : () {
                              if (formkey.currentState!.validate()) {
                                final name = nameController.text;
                                final username = usernameController.text;
                                final password = passwordController.text;
                                final role = roleController.text;

                                context.read<UserBloc>().add(
                                  UserStore({'name': name, 'username': username, 'password': password, 'role': role}),
                                );
                              }
                            },
                      label: Text(process ? AppText.process : AppText.save),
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
