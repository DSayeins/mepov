import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';

class UserEditForm extends StatefulWidget {
  const UserEditForm({super.key, required this.user});

  final User user;

  @override
  State<UserEditForm> createState() => _UserEditFormState();
}

class _UserEditFormState extends State<UserEditForm> {
  User get user => widget.user;

  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final roleController = TextEditingController();
  final passwordController = TextEditingController();

  final formkey = GlobalKey<FormState>();

  bool process = false;

  @override
  void initState() {
    super.initState();

    nameController.text = user.name;
    usernameController.text = user.username;
    roleController.text = user.role;
  }

  @override
  void dispose() {
    super.dispose();

    nameController.dispose();
    usernameController.dispose();
    roleController.dispose();
    passwordController.dispose();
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
                  decoration: customInputDecoration(label: "Mot de passe"),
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
                      roleController.clear();

                      context.read<UserBloc>().add(UserInit());
                      Navigator.pop(context);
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
                                final role = roleController.text;
                                final password = passwordController.text;

                                User finish = user;

                                if (password != '') {
                                  finish = user.copyWith(password: Hash.make(password));
                                }

                                context.read<UserBloc>().add(
                                  UserUpdate(finish.copyWith(name: name, username: username, role: role)),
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
