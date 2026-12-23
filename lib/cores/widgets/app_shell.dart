import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/sidebar_settings.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/cores/router/app_destinations.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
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
  final Map<String, Object?> _sectionValues = {};

  @override
  void initState() {
    super.initState();
    context.read<CreditCountCubit>().load();
    // Surveillance de la clôture de la veille tant qu'une session est ouverte.
    sl<ClosureGuard>().start();
    sl<SidebarSettings>().load();
  }

  @override
  void dispose() {
    sl<ClosureGuard>().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, curr) => curr is AuthLoggedOut,
      listener: (context, _) => context.go(AppRoutes.auth),
      child: CallbackShortcuts(
        bindings: _sectionShortcuts(context),
        // Focus par défaut : sans lui, les raccourcis ne sont pas captés tant que rien n'a le focus.
        child: Focus(
          autofocus: true,
          child: SectionMemory(values: _sectionValues, child: _buildScaffold()),
        ),
      ),
    );
  }

  /// Ctrl+1 à Ctrl+9 : entrées de la barre latérale, dans l'ordre affiché pour ce rôle.
  static Map<ShortcutActivator, VoidCallback> _sectionShortcuts(
    BuildContext context,
  ) {
    final destinations = visibleDestinations(
      isAdmin: sl<UserService>().isAdmin,
    );
    return {
      for (var i = 0; i < destinations.length && i < _digits.length; i++)
        SingleActivator(_digits[i], control: true): () =>
            context.go(destinations[i].route),
    };
  }

  static const _digits = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ];

  Widget _buildScaffold() {
    return Scaffold(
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
    );
  }
}
