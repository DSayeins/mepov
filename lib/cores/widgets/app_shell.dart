import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/launch/presentation/bloc/launch_bloc.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';

part 'app_sidebar.dart';
part 'app_top_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    context.read<CreditCountCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LaunchBloc, LaunchState>(
          listenWhen: (_, curr) => curr is LaunchUnauthenticated,
          listener: (context, _) => context.go(AppRoutes.login),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (_, curr) => curr is AuthLoggedOut,
          listener: (context, _) => context.go(AppRoutes.auth),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bgBase,
        body: Row(
          children: [
            const AppSidebar(key: Key('sidebar')),
            Expanded(
              child: Column(
                children: [
                  const AppTopBar(),
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
