import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/delete_confirmation_dialog.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';
import 'package:mepov/features/user/views/components/user_create_form.dart';
import 'package:mepov/features/user/views/components/user_edit_form.dart';

// ─────────────────────────────────────────────
//  USER SCREEN
// ─────────────────────────────────────────────

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> with NotificationMixin<UserScreen> {
  List<User> _users = [];

  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(UserInit());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserProvideData) _users = state.users;
        if (state is UserFailure) showError(state.message);
        if (state is UserSuccess) showSuccess(AppTexts.successSave);
        if (state is UserDeleteSuccess) {
          showSuccess('Utilisateur supprimé');
          context.read<UserBloc>().add(UserInit());
        }
      },
      builder: (context, state) {
        if (state is UserProvideData) _users = state.users;
        return BaseScreenLayout(
          header: ScreenHeader(
            title: 'Utilisateurs',
            subtitle: _buildSubtitle(_users.length),
            icon: FontAwesomeIcons.users,
            actions: [
              ActionButton(
                label: AppTexts.add,
                icon: FontAwesomeIcons.plus,
                size: ActionButtonSize.small,
                onPressed: _openCreateForm,
              ),
            ],
          ),
          body: ContentSwitcher<User>(
            data: _users,
            isLoading: state is UserLoading,
            error: state is UserFailure ? state.message : null,
            emptyIcon: FontAwesomeIcons.users,
            emptyMessage: 'Aucun utilisateur',
            emptySubtitle: 'Les utilisateurs créés apparaîtront ici',
            onRetry: () => context.read<UserBloc>().add(UserInit()),
            onBuildSuccess: (users) => _UserList(users: users),
          ),
        );
      },
    );
  }

  Widget _buildSubtitle(int count) => Text(
    '$count utilisateur${count > 1 ? 's' : ''}',
    style: const TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textSecondary),
  );

  void _openCreateForm() {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<UserBloc>(),
        child: const UserCreateForm(),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  USER LIST
// ─────────────────────────────────────────────

class _UserList extends StatelessWidget {
  const _UserList({required this.users});
  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _UserItem(user: users[index]),
    );
  }
}

// ─────────────────────────────────────────────
//  USER ITEM
// ─────────────────────────────────────────────

class _UserItem extends StatefulWidget {
  const _UserItem({required this.user});
  final User user;

  @override
  State<_UserItem> createState() => _UserItemState();
}

class _UserItemState extends State<_UserItem> {
  bool _hovered = false;

  User get _user => widget.user;
  bool get _isActive => _user.state;
  Color get _color => _isActive ? AppColors.success : AppColors.danger;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: _hovered ? _color.withValues(alpha: 0.25) : AppColors.border,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Barre latérale colorée ──
                SizedBox(width: 3, child: ColoredBox(color: _color)),

                // ── Contenu ─────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        _buildAvatar(),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: _buildInfo()),
                        _buildRoleBadge(),
                        const SizedBox(width: AppSpacing.lg),
                        _buildActions(context),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final initials = _user.name.trim().split(' ')
        .take(2)
        .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
        .join();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: _color.withValues(alpha: 0.25)),
      ),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _user.name,
          style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            const Icon(FontAwesomeIcons.at, size: 10, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(_user.username, style: AppTextStyles.bodySmall.copyWith(fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildRoleBadge() {
    final isAdmin = _user.isAdmin;
    final color = isAdmin ? AppColors.accent : AppColors.textSecondary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isAdmin ? AppColors.accent.withValues(alpha: 0.1) : AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: isAdmin ? AppColors.accent.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
        child: Text(
          _user.role.label.toUpperCase(),
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Toggle actif/inactif ──
        _ActionBtn(
          icon: _isActive ? FontAwesomeIcons.toggleOn : FontAwesomeIcons.toggleOff,
          color: _isActive ? AppColors.success : AppColors.textMuted,
          tooltip: _isActive ? 'Désactiver' : 'Activer',
          onTap: () => context.read<UserBloc>().add(UserToggleState(_user)),
        ),
        const SizedBox(width: AppSpacing.xs),

        // ── Modifier ──
        _ActionBtn(
          icon: FontAwesomeIcons.pen,
          color: AppColors.accent,
          tooltip: 'Modifier',
          onTap: () => showDialog(
            context: context,
            builder: (_) => BlocProvider.value(
              value: context.read<UserBloc>(),
              child: UserEditForm(user: _user),
            ),
          ),
        ),

        // ── Supprimer (non admin) ──
        if (!_user.isAdmin) ...[
          const SizedBox(width: AppSpacing.xs),
          _ActionBtn(
            icon: FontAwesomeIcons.trash,
            color: AppColors.danger,
            tooltip: 'Supprimer',
            onTap: () async {
              final confirmed = await showDeleteConfirmation(
                context: context,
                title: 'Supprimer l\'utilisateur',
                message: 'Voulez-vous supprimer « ${_user.name} » ?',
              );
              if (confirmed && context.mounted) {
                context.read<UserBloc>().add(UserDelete(_user.id));
              }
            },
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ACTION BUTTON
// ─────────────────────────────────────────────

class _ActionBtn extends StatefulWidget {
  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.15)
                  : widget.color.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Center(
              child: Icon(widget.icon, size: 13, color: widget.color),
            ),
          ),
        ),
      ),
    );
  }
}
