import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/background.dart';
import 'package:mepov/cores/components/custom_cell.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_snackbar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/large_title.dart';
import 'package:mepov/cores/components/question_dialog.dart';
import 'package:mepov/cores/components/row_background.dart';
import 'package:mepov/cores/components/text_no_data_found.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';
import 'package:mepov/features/user/views/components/user_create_form.dart';
import 'package:mepov/features/user/views/components/user_edit_form.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  List<User> users = [];

  @override
  void initState() {
    super.initState();

    context.read<UserBloc>().add(UserInit());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Background(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LargeTitle(text: "Liste des utilisateurs"),
              OutlinedButton(
                onPressed: () {
                  showDialog(context: context, builder: (ctx) => UserCreateForm());
                },
                child: Text("Ajouter"),
              ),
            ],
          ),
        ),
        Height(),
        Expanded(
          child: Background(
            child: BlocConsumer<UserBloc, UserState>(
              listener: (context, state) {
                if (state is UserFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(errorSnackbar(message: state.message));
                }
              },
              builder: (context, state) {
                if (state is UserProvideData) {
                  users = state.users;
                } else if (state is UserLoading) {
                  return CustomCircBar();
                }

                return users.isEmpty
                    ? TextNoDataFound()
                    : ListView.builder(
                        itemBuilder: (context, index) {
                          final user = users[index];
                          Color color = Colors.teal.shade100;

                          List<PopupMenuItem> items = [
                            PopupMenuItem(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => UserEditForm(user: user),
                                );
                              },
                              child: Text("Modifier"),
                            ),
                          ];

                          if (user.role != 'admin') {
                            items.add(
                              PopupMenuItem(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => QuestionDialog(
                                      question: "Voulez-vous supprimer l'utilisateur ${user.name} ?",
                                      action: () {
                                        context.read<UserBloc>().add(UserDelete(user.id));
                                      },
                                    ),
                                  );
                                },
                                child: Text("Supprimer"),
                              ),
                            );
                          }

                          if (!user.state) {
                            color = Colors.red.shade100;
                          }

                          return RowBackground(
                            color: color,
                            margin: index > 0 ? 10 : 0,
                            child: Row(
                              children: [
                                CustomCell(title: "Nom", value: user.name),
                                CustomCell(title: "Nom d'utilisateur", value: user.username),
                                CustomCell(title: "Etat", value: user.state ? "Actif" : "Inactif"),
                                CustomCell(title: "Role", value: user.role),
                                PopupMenuButton(
                                  itemBuilder: (context) {
                                    return items;
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        itemCount: users.length,
                      );
              },
            ),
          ),
        ),
      ],
    );
  }
}
