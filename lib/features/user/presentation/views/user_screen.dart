import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';
import 'package:mepov/features/user/presentation/views/user_form_dialog.dart';
import 'package:mepov/features/user/presentation/views/user_table.dart';

// ─────────────────────────────────────────────
//  USER SCREEN
// ─────────────────────────────────────────────

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserBloc>()..add(const LoadUsersRequested()),
      child: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserFailure) {
            context.showSnackBar(state.message, type: SnackBarType.error);
          } else if (state is UserCreated) {
            context.showSnackBar(AppTexts.userAdd, type: SnackBarType.success);
          } else if (state is UserUpdated) {
            context.showSnackBar(AppTexts.userEdit, type: SnackBarType.success);
          } else if (state is UserDeleted) {
            context.showSnackBar(AppTexts.userDelete, type: SnackBarType.success);
          }
        },
        child: const _UserView(),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _UserView extends StatelessWidget {
  const _UserView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: AppSpacing.xl),
          const Expanded(child: UserContent()),
        ],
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
            Text(AppTexts.userTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                final count = usersFrom(state).length;
                return Text('$count utilisateur${count > 1 ? "s" : ""}', style: AppTextStyles.bodySm);
              },
            ),
          ],
        ),
        const Spacer(),
        AppRefreshButton(onTap: () => context.read<UserBloc>().add(const LoadUsersRequested())),
        const SizedBox(width: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => UserFormDialog.show(context),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppTexts.userAdd),
        ),
      ],
    );
  }
}
