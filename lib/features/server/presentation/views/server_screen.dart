import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';

part 'server_list_item.dart';
part 'server_add_dialog.dart';

class ServerScreen extends StatelessWidget {
  const ServerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ServerBloc>()..add(const LoadServersRequested()),
      child: const _ServerView(),
    );
  }
}

class _ServerView extends StatelessWidget {
  const _ServerView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ServerBloc, ServerState>(
      listener: (context, state) {
        if (state is ServerFailure) context.showSnackBar(state.message, type: SnackBarType.error);
        if (state is ServerLoaded) {
          final prev = context.read<ServerBloc>().state;
          if (prev is ServerLoading) {
            // feedback silencieux après opération
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgBase,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.h1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTexts.serverTitle, style: AppTextStyles.display),
                  const SizedBox(height: AppSpacing.sm),
                  Text(AppTexts.serverSubtitle, style: AppTextStyles.bodySm),
                  const SizedBox(height: AppSpacing.h1),
                  const Expanded(child: _ServerList()),
                  const SizedBox(height: AppSpacing.lg),
                  _BottomActions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerList extends StatelessWidget {
  const _ServerList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServerBloc, ServerState>(
      builder: (context, state) {
        if (state is ServerLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ServerLoaded && state.servers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.dns_outlined, size: 48, color: AppColors.textMuted),
                const SizedBox(height: AppSpacing.md),
                Text(AppTexts.serverEmpty, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                Text(AppTexts.serverEmptySubtitle, style: AppTextStyles.bodySm),
              ],
            ),
          );
        }
        if (state is ServerLoaded) {
          return ListView.separated(
            itemCount: state.servers.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, index) => _ServerListItem(server: state.servers[index]),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _BottomActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _ServerAddDialog.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(AppTexts.serverAdd),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.launch),
            child: const Text(AppTexts.serverContinue),
          ),
        ),
      ],
    );
  }
}
