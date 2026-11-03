part of 'client_screen.dart';

// ─────────────────────────────────────────────
//  CLIENT CONTENT
// ─────────────────────────────────────────────

class _ClientContent extends StatelessWidget {
  const _ClientContent({required this.searchQuery});

  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientBloc, ClientState>(
      buildWhen: (_, curr) => curr is ClientLoading || curr is ClientLoaded || curr is ClientFailure,
      builder: (context, state) {
        final isLoading = state is ClientLoading;

        final all = state is ClientLoaded ? state.clients : <Client>[];

        final items = searchQuery.isEmpty
            ? all
            : all
                  .where(
                    (c) =>
                        c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                        (c.phone?.contains(searchQuery) ?? false),
                  )
                  .toList();

        final noResults = searchQuery.isNotEmpty && items.isEmpty && all.isNotEmpty;

        final empty = noResults
            ? (
                icon: Icons.search_off_rounded,
                title: AppTexts.noData,
                subtitle: '"$searchQuery" — aucun résultat',
                action: null as Widget?,
              )
            : (
                icon: Icons.people_outline_rounded,
                title: AppTexts.clientEmptyTitle,
                subtitle: AppTexts.clientEmptySubtitle,
                action:
                    FilledButton.icon(
                          onPressed: () => ClientFormDialog.show(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text(AppTexts.add),
                        )
                        as Widget?,
              );

        return AppTable<Client>(
          columns: _clientColumns,
          items: items,
          isLoading: isLoading,
          error: state is ClientFailure ? state.message : null,
          onRetry: () => context.read<ClientBloc>().add(const LoadClientsRequested()),
          emptyIcon: empty.icon,
          emptyTitle: empty.title,
          emptySubtitle: empty.subtitle,
          emptyAction: empty.action,
          actionsWidth: 72,
          actionsBuilder: (c) => [
            AppTableAction(
              icon: Icons.edit_outlined,
              hoverColor: AppColors.accent,
              tooltip: AppTexts.edit,
              onTap: () => ClientFormDialog.show(context, client: c),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppTableAction(
              icon: Icons.delete_outline_rounded,
              hoverColor: AppColors.danger,
              tooltip: AppTexts.delete,
              onTap: () => _confirmDelete(context, c),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, Client client) {
    showConfirmDialog(
      context: context,
      title: AppTexts.delete,
      message: AppTexts.clientDeleteConfirm,
      isDanger: true,
      onConfirm: () => context.read<ClientBloc>().add(DeleteClientRequested(client.id)),
    );
  }
}

// ─────────────────────────────────────────────
//  COLONNES
// ─────────────────────────────────────────────

final _clientColumns = <AppTableColumn<Client>>[
  AppTableColumn(
    label: AppTexts.clientName,
    flex: 4,
    cellBuilder: (c) => Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            c.initial,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(c.name, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  ),
  AppTableColumn(
    label: AppTexts.clientPhone,
    width: const AppColumnWidth.intrinsic(),
    cellBuilder: (c) => Text(
      c.phone ?? '—',
      style: c.phone != null
          ? AppTextStyles.amountXs.copyWith(color: AppColors.textSecondary)
          : AppTextStyles.body.copyWith(color: AppColors.textMuted),
    ),
  ),
];
