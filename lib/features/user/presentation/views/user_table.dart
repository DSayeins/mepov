import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';
import 'package:mepov/features/user/presentation/views/user_form_dialog.dart';

// ─────────────────────────────────────────────
//  USER CONTENT
// ─────────────────────────────────────────────

class UserContent extends StatelessWidget {
  const UserContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      buildWhen: (_, curr) =>
          curr is UserLoading ||
          curr is UserInitial ||
          curr is UserLoaded ||
          curr is UserProcessing ||
          curr is UserCreated ||
          curr is UserUpdated ||
          curr is UserDeleted ||
          curr is UserFailure,
      builder: (context, state) {
        final isLoading = state is UserLoading || state is UserInitial;
        final users = usersFrom(state);

        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (users.isEmpty) {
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
                  child: const Icon(Icons.people_outline, size: 24, color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(AppTexts.userEmpty, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                Text(AppTexts.userEmptySubtitle, style: AppTextStyles.bodySm),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: () => UserFormDialog.show(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text(AppTexts.userAdd),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: users.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, i) => _UserCard(user: users[i]),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  USER CARD
// ─────────────────────────────────────────────

class _UserCard extends StatefulWidget {
  const _UserCard({required this.user});

  final User user;

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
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
          border: Border.all(color: _hovered ? AppColors.border.withValues(alpha: 0.8) : AppColors.border),
        ),
        child: Row(
          children: [
            _buildAvatar(u),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: _buildInfo(u)),
            const SizedBox(width: AppSpacing.lg),
            _buildActions(context, u),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(User u) {
    final (_, color, bg) = _roleStyle(u.role);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      alignment: Alignment.center,
      child: Text(
        u.name.isNotEmpty ? u.name[0].toUpperCase() : '?',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  Widget _buildInfo(User u) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(u.name, style: AppTextStyles.bodyMedium),
            const SizedBox(width: AppSpacing.sm),
            UserRoleBadge(role: u.role),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('@${u.username}', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
      ],
    );
  }

  Widget _buildActions(BuildContext context, User u) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => UserFormDialog.show(context, user: u),
          icon: const Icon(Icons.edit_outlined, size: 16),
          color: AppColors.textSecondary,
          tooltip: AppTexts.edit,
        ),
        if (u.role != UserRole.admin)
          IconButton(
            onPressed: () => showConfirmDialog(
              context: context,
              title: AppTexts.userDelete,
              message: AppTexts.userDeleteConfirm,
              isDanger: true,
              onConfirm: () => context.read<UserBloc>().add(DeleteUserRequested(u.id)),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            color: AppColors.danger,
            tooltip: AppTexts.delete,
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ROLE BADGE
// ─────────────────────────────────────────────

(String, Color, Color) _roleStyle(UserRole role) => switch (role) {
  UserRole.admin => (AppTexts.userRoleAdmin, AppColors.accent, AppColors.accentSoft),
  UserRole.manager => (AppTexts.userRoleManager, AppColors.warning, AppColors.warningSoft),
  UserRole.cashier => (AppTexts.userRoleCashier, AppColors.textMuted, AppColors.bgElevated),
};

class UserRoleBadge extends StatelessWidget {
  const UserRoleBadge({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = _roleStyle(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HELPER
// ─────────────────────────────────────────────

List<User> usersFrom(UserState state) => switch (state) {
  UserLoaded(:final users) => users,
  UserProcessing(:final users) => users,
  UserCreated(:final users) => users,
  UserUpdated(:final users) => users,
  UserDeleted(:final users) => users,
  UserFailure(:final users) => users ?? [],
  _ => [],
};
