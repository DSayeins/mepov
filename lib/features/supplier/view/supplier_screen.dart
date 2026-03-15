import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/supplier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/supplier/view/bloc/supplier_bloc.dart';
import 'package:mepov/features/supplier/view/components/supplier_create_form.dart';
import 'package:mepov/features/supplier/view/components/supplier_edit_form.dart';

// ─────────────────────────────────────────────
//  SUPPLIER SCREEN
// ─────────────────────────────────────────────

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> with NotificationMixin<SupplierScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<SupplierBloc>().add(const SupplierInit());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreateForm() {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(value: context.read<SupplierBloc>(), child: const SupplierCreateForm()),
    );
  }

  void _showEditForm(Supplier supplier) {
    showDialog(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: context.read<SupplierBloc>(), child: SupplierEditForm(supplier: supplier)),
    );
  }

  void _confirmDelete(Supplier supplier) {
    showDialog(
      context: context,
      builder: (_) => _DeleteDialog(
        name: supplier.name,
        onConfirm: () => context.read<SupplierBloc>().add(SupplierDelete(supplier.id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SupplierBloc, SupplierState>(
      listener: (context, state) {
        if (state is SupplierCreated) showSuccess('Fournisseur ajouté');
        if (state is SupplierUpdated) showSuccess('Fournisseur modifié');
        if (state is SupplierDeleted) showSuccess('Fournisseur supprimé');
        if (state is SupplierError) showError(state.message);
      },
      child: BlocBuilder<SupplierBloc, SupplierState>(
        builder: (context, state) {
          final suppliers = state is SupplierLoaded ? state.suppliers : <Supplier>[];

          return BaseScreenLayout(
            header: ScreenHeader(
              title: 'Fournisseurs',
              subtitle: Text(
                '${suppliers.length} fournisseur${suppliers.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
              icon: FontAwesomeIcons.truck,
              actions: [
                ActionButton(
                  label: 'Nouveau fournisseur',
                  icon: FontAwesomeIcons.plus,
                  onPressed: _showCreateForm,
                ),
              ],
            ),
            body: Column(
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hint: 'Rechercher un fournisseur...',
                  onChanged: (q) => context.read<SupplierBloc>().add(SupplierSearch(q)),
                  onClear: () => context.read<SupplierBloc>().add(const SupplierSearch('')),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: ContentSwitcher<Supplier>(
                    data: suppliers,
                    isLoading: state is SupplierLoading,
                    error: state is SupplierError ? state.message : null,
                    emptyIcon: FontAwesomeIcons.truck,
                    emptyMessage: 'Aucun fournisseur',
                    emptySubtitle: 'Ajoutez votre premier fournisseur',
                    onRetry: () => context.read<SupplierBloc>().add(const SupplierInit()),
                    onBuildSuccess: (items) => _SupplierListView(
                      suppliers: items,
                      onEdit: _showEditForm,
                      onDelete: _confirmDelete,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SUPPLIER LIST VIEW
// ─────────────────────────────────────────────

class _SupplierListView extends StatelessWidget {
  const _SupplierListView({required this.suppliers, required this.onEdit, required this.onDelete});

  final List<Supplier> suppliers;
  final ValueChanged<Supplier> onEdit;
  final ValueChanged<Supplier> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: suppliers.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => _SupplierCard(supplier: suppliers[i], onEdit: onEdit, onDelete: onDelete),
    );
  }
}

// ─────────────────────────────────────────────
//  SUPPLIER CARD
// ─────────────────────────────────────────────

class _SupplierCard extends StatefulWidget {
  const _SupplierCard({required this.supplier, required this.onEdit, required this.onDelete});

  final Supplier supplier;
  final ValueChanged<Supplier> onEdit;
  final ValueChanged<Supplier> onDelete;

  @override
  State<_SupplierCard> createState() => _SupplierCardState();
}

class _SupplierCardState extends State<_SupplierCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.supplier;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: _hovered ? AppColors.borderStrong : AppColors.border),
        ),
        child: Row(
          children: [
            // ── Avatar ───────────────────────────
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Center(
                child: Text(
                  s.name.isNotEmpty ? s.name[0].toUpperCase() : '?',
                  style: AppTextStyles.bodyStrong.copyWith(color: AppColors.accent),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // ── Infos ────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: AppTextStyles.bodyStrong),
                  if (s.phone.isNotEmpty || s.email.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      [if (s.phone.isNotEmpty) s.phone, if (s.email.isNotEmpty) s.email].join(' · '),
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                  if (s.address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(s.address, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),

            // ── Actions ──────────────────────────
            if (_hovered) ...[
              IconButton(
                onPressed: () => widget.onEdit(s),
                icon: const Icon(FontAwesomeIcons.penToSquare, size: 14, color: AppColors.accent),
                tooltip: 'Modifier',
              ),
              IconButton(
                onPressed: () => widget.onDelete(s),
                icon: const Icon(FontAwesomeIcons.trash, size: 14, color: AppColors.danger),
                tooltip: 'Supprimer',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DELETE DIALOG
// ─────────────────────────────────────────────

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.name, required this.onConfirm});
  final String name;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          const Icon(FontAwesomeIcons.trash, color: AppColors.danger, size: 16),
          const SizedBox(width: 10),
          Text('Supprimer le fournisseur', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15)),
        ],
      ),
      content: Text('Supprimer "$name" ? Cette action est irréversible.', style: AppTextStyles.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Supprimer'),
        ),
      ],
    );
  }
}
