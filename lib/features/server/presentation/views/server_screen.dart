import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';

part 'server_dialog.dart';

// ─────────────────────────────────────────────
//  SERVER SCREEN
// ─────────────────────────────────────────────

class ServerScreen extends StatelessWidget {
  const ServerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ServerBloc>()..add(const LoadServersRequested()), child: const _ServerView());
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _ServerView extends StatelessWidget {
  const _ServerView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ServerBloc, ServerState>(
      listener: (context, state) {
        if (state is ServerFailure) context.showSnackBar(state.message, type: SnackBarType.error);
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: AppSpacing.xl),
            const Expanded(child: _ServerList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.navServer, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<ServerBloc, ServerState>(
              buildWhen: (_, curr) => curr is ServerLoading || curr is ServerLoaded,
              builder: (context, state) {
                if (state is! ServerLoaded) return const SizedBox.shrink();
                final count = state.servers.length;
                return Text(AppTexts.serverCount(count), style: AppTextStyles.bodySm);
              },
            ),
          ],
        ),
        const Spacer(),
        AppRefreshButton(onTap: () => context.read<ServerBloc>().add(const LoadServersRequested())),
        if (_canManageServers) ...[
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(
            onPressed: () => _ServerDialog.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(AppTexts.serverAdd),
          ),
        ],
      ],
    );
  }
}

/// Ajouter, activer, modifier ou supprimer un serveur : administrateurs seulement. Tout le monde garde
/// « Se connecter » sur le serveur actif, pour coller un nouveau jeton après une connexion expirée.
bool get _canManageServers => sl<UserService>().isAdmin;

// ─────────────────────────────────────────────
//  LIST
// ─────────────────────────────────────────────

class _ServerList extends StatefulWidget {
  const _ServerList();

  @override
  State<_ServerList> createState() => _ServerListState();
}

class _ServerListState extends State<_ServerList> {
  // Dernière liste chargée : reste affichée si une opération (ajout, activation…) échoue.
  List<Server>? _lastServers;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServerBloc, ServerState>(
      buildWhen: (_, curr) => curr is ServerLoading || curr is ServerLoaded || curr is ServerFailure,
      builder: (context, state) {
        if (state is ServerLoading) {
          return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
        }

        if (state is ServerLoaded) _lastServers = state.servers;
        if (state is ServerFailure && _lastServers == null) {
          return AppErrorState(
            message: state.message,
            onRetry: () => context.read<ServerBloc>().add(const LoadServersRequested()),
          );
        }

        final servers = _lastServers ?? <Server>[];

        if (servers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.dns_outlined, size: 24, color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(AppTexts.serverEmpty, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _canManageServers ? AppTexts.serverEmptySubtitle : AppTexts.serverEmptyNotAdmin,
                  style: AppTextStyles.bodySm,
                ),
                if (_canManageServers) ...[
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton.icon(
                    onPressed: () => _ServerDialog.show(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(AppTexts.serverAdd),
                  ),
                ],
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: servers.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, i) => _ServerCard(server: servers[i]),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  CARD
// ─────────────────────────────────────────────

class _ServerCard extends StatefulWidget {
  const _ServerCard({required this.server});

  final Server server;

  @override
  State<_ServerCard> createState() => _ServerCardState();
}

class _ServerCardState extends State<_ServerCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.server;
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: s.isActive
                ? AppColors.accent.withValues(alpha: 0.5)
                : _hovered
                ? AppColors.border.withValues(alpha: 0.8)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            _buildIndicator(s),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: _buildInfo(s)),
            const SizedBox(width: AppSpacing.lg),
            _buildActions(context, s),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator(Server s) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: s.isActive ? AppColors.accentSoft : AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.dns_outlined, size: 18, color: s.isActive ? AppColors.accent : AppColors.textMuted),
    );
  }

  Widget _buildInfo(Server s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(s.name, style: AppTextStyles.bodyMedium),
            const SizedBox(width: AppSpacing.sm),
            if (s.isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  AppTexts.serverActive,
                  style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: AppColors.success),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(s.baseUrl, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
      ],
    );
  }

  Future<void> _connect(BuildContext context) async {
    final token = await _TokenDialog.show(context);
    if (token == null || token.isEmpty) return;
    await sl<TokenStorageService>().save(token);
    // Nouveau token : la connexion expirée signalée dans la barre du haut est levée.
    sl<SyncStatusService>().clear();
    if (!context.mounted) return;
    context.showSnackBar(AppTexts.successLogin);
  }

  Widget _buildActions(BuildContext context, Server s) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (s.isActive) ...[
          TextButton.icon(
            onPressed: () => _connect(context),
            icon: const Icon(Icons.login_rounded, size: 14),
            label: const Text(AppTexts.authLoginButton),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        if (_canManageServers) ...[
          if (!s.isActive)
            TextButton(
              onPressed: () => context.read<ServerBloc>().add(ActivateServerRequested(s.id)),
              child: const Text(AppTexts.serverActivate),
            ),
          if (!s.isActive) const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: () => _ServerDialog.show(context, server: s),
            icon: const Icon(Icons.edit_outlined, size: 16),
            color: AppColors.textSecondary,
            tooltip: AppTexts.edit,
          ),
          IconButton(
            onPressed: () => showConfirmDialog(
              context: context,
              title: AppTexts.delete,
              message: AppTexts.serverDeleteConfirm,
              isDanger: true,
              onConfirm: () => context.read<ServerBloc>().add(DeleteServerRequested(s.id)),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            color: AppColors.danger,
            tooltip: AppTexts.delete,
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  TOKEN DIALOG
// ─────────────────────────────────────────────

class _TokenDialog extends StatefulWidget {
  const _TokenDialog();

  static Future<String?> show(BuildContext context) =>
      showFormDialog<String>(context: context, builder: (_) => const _TokenDialog());

  @override
  State<_TokenDialog> createState() => _TokenDialogState();
}

class _TokenDialogState extends State<_TokenDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: const Text(AppTexts.authLoginButton),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.serverTokenLabel, style: AppTextStyles.bodySm),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              label: AppTexts.serverTokenLabel,
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                maxLines: 4,
                style: AppTextStyles.inputMono,
                decoration: InputDecoration(
                  hintText: AppTexts.serverTokenHint,
                  hintStyle: AppTextStyles.inputHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        FilledButton(onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()), child: const Text(AppTexts.save)),
      ],
    );
  }
}
