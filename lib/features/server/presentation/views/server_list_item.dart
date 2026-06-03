part of 'server_screen.dart';

class _ServerListItem extends StatelessWidget {
  const _ServerListItem({required this.server});

  final Server server;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: server.isActive ? AppColors.accent : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: server.isActive ? AppColors.success : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(server.name, style: AppTextStyles.bodyMedium),
                Text(server.baseUrl, style: AppTextStyles.caption),
              ],
            ),
          ),
          if (!server.isActive)
            TextButton(
              onPressed: () => context.read<ServerBloc>().add(ActivateServerRequested(server.id)),
              child: const Text(AppTexts.serverActivate),
            ),
          IconButton(
            onPressed: () => _ServerAddDialog.show(context, server: server),
            icon: const Icon(Icons.edit_outlined, size: 18),
            color: AppColors.textSecondary,
          ),
          IconButton(
            onPressed: () => context.read<ServerBloc>().add(DeleteServerRequested(server.id)),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: AppColors.danger,
          ),
        ],
      ),
    );
  }
}
