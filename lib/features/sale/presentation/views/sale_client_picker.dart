part of 'sale_cart_panel.dart';

// ─────────────────────────────────────────────
//  CLIENT PICKER
// ─────────────────────────────────────────────

class _ClientPicker extends StatefulWidget {
  const _ClientPicker({required this.selected, required this.onSelected});

  final Client? selected;
  final ValueChanged<Client> onSelected;

  @override
  State<_ClientPicker> createState() => _ClientPickerState();
}

class _ClientPickerState extends State<_ClientPicker> {
  bool _hovered = false;

  void _open() {
    showDialog<Client>(context: context, builder: (_) => const _ClientPickerDialog()).then((client) {
      if (client != null) widget.onSelected(client);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasClient = widget.selected != null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: _Pressable(
        onTap: _open,
        builder: (focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 36 * _s(context),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgHover : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: focused ? AppColors.accent : (hasClient ? AppColors.warning : AppColors.border),
              width: hasClient || focused ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                hasClient ? Icons.person_rounded : Icons.person_add_outlined,
                size: 16,
                color: hasClient ? AppColors.warning : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  hasClient ? widget.selected!.name : AppTexts.clientSelect,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: hasClient ? FontWeight.w500 : FontWeight.w400,
                    color: hasClient ? AppColors.textPrimary : AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.selected?.phone != null) ...[
                Text(widget.selected!.phone!, style: AppTextStyles.caption),
                const SizedBox(width: AppSpacing.xs),
              ],
              Icon(Icons.expand_more_rounded, size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CLIENT PICKER DIALOG
// ─────────────────────────────────────────────

class _ClientPickerDialog extends StatefulWidget {
  const _ClientPickerDialog();

  @override
  State<_ClientPickerDialog> createState() => _ClientPickerDialogState();
}

class _ClientPickerDialogState extends State<_ClientPickerDialog> {
  String _search = '';

  // Client créé depuis cette fenêtre, sélectionné une fois son enregistrement confirmé.
  Client? _created;

  Future<void> _createClient() async {
    final client = await ClientFormDialog.show(context);
    if (client != null) setState(() => _created = client);
  }

  void _onClientState(BuildContext context, ClientState state) {
    final created = _created;
    if (created == null) return;
    if (state is ClientOperationSuccess) {
      context.read<ClientBloc>().add(const LoadClientsRequested());
      Navigator.of(context).pop(created);
    } else if (state is ClientFailure) {
      setState(() => _created = null);
      context.showSnackBar(state.message, type: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientBloc, ClientState>(listener: _onClientState, child: _buildDialog(context));
  }

  Widget _buildDialog(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 400,
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(child: Text(AppTexts.clientSelect, style: AppTextStyles.h2)),
                  TextButton.icon(
                    onPressed: _created == null ? _createClient : null,
                    icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
                    label: const Text(AppTexts.clientNew),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: AppTexts.search,
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
                onChanged: (v) => setState(() => _search = v.toLowerCase()),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            Expanded(
              child: BlocBuilder<ClientBloc, ClientState>(
                builder: (context, state) {
                  if (state is ClientLoading || state is ClientInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final clients = state is ClientLoaded ? state.clients : <Client>[];
                  final filtered = _search.isEmpty
                      ? clients
                      : clients
                            .where(
                              (c) => c.name.toLowerCase().contains(_search) || (c.phone?.contains(_search) ?? false),
                            )
                            .toList();

                  if (filtered.isEmpty) {
                    return Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (_, i) =>
                        _ClientTile(client: filtered[i], onTap: () => Navigator.of(context).pop(filtered[i])),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientTile extends StatefulWidget {
  const _ClientTile({required this.client, required this.onTap});

  final Client client;
  final VoidCallback onTap;

  @override
  State<_ClientTile> createState() => _ClientTileState();
}

class _ClientTileState extends State<_ClientTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: _Pressable(
        onTap: widget.onTap,
        builder: (focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered || focused ? AppColors.bgElevated : AppColors.bgSurface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  widget.client.initial,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accent),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.client.name, style: AppTextStyles.bodyMedium),
                    if (widget.client.phone != null) Text(widget.client.phone!, style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
