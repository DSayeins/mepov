import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/components/custom_circ_bar.dart';
import 'package:mepov/cores/components/error_snackbar.dart';
import 'package:mepov/cores/components/height.dart';
import 'package:mepov/cores/components/medium_title.dart';
import 'package:mepov/cores/constantes/custom_input_decoration.dart';
import 'package:mepov/features/app/view/app_screen.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formkey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool process = false;
  bool visible = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthInit());
  }

  @override
  void dispose() {
    super.dispose();

    usernameController.dispose();
    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          process = false;
          ScaffoldMessenger.of(context).showSnackBar(errorSnackbar(message: state.error));
        }
      },
      builder: (context, state) {
        if (state is AuthLoading) {
          return const CustomCircBar();
        } else if (state is AuthAuthenticated) {
          process = false;

          usernameController.clear();
          passwordController.clear();

          final user = state.user;

          return AppScreen(user: user);
        } else if (state is AuthProcess) {
          process = true;
        }

        return Center(
          child: Container(
            width: 400,
            height: 300,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.circular(12)),
            child: Form(
              key: formkey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MediumTitle(text: "Se connecter"),
                  Height(value: 30),
                  TextFormField(
                    controller: usernameController,
                    decoration: customInputDecoration(label: "Nom d'utilisateur"),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez entrer votre nom d'utilisateur";
                      }
                      return null;
                    },
                  ),
                  Height(value: 20),
                  TextFormField(
                    controller: passwordController,
                    decoration: customInputDecoration(
                      label: "Mot de passe",
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            visible = !visible;
                          });
                        },
                        icon: Icon(!visible ? Icons.visibility : Icons.visibility_off),
                      ),
                    ),
                    obscureText: !visible,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez entrer votre mot de passe";
                      }
                      return null;
                    },
                  ),
                  Height(value: 30),
                  FilledButton(
                    onPressed: process
                        ? null
                        : () {
                            if (formkey.currentState!.validate()) {
                              final username = usernameController.text;
                              final password = passwordController.text;

                              context.read<AuthBloc>().add(AuthLogin({'username': username, 'password': password}));
                            }
                          },
                    child: Text("Connexion"),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
