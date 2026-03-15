import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
import 'package:mepov/features/movement/view/components/movement_action_form.dart';

enum MovementTypeFilter { all, entry, exit }

// ─────────────────────────────────────────────
//  MOVEMENT SCREEN
// ─────────────────────────────────────────────

class MovementScreen extends StatefulWidget {
  const MovementScreen({super.key, required this.product, this.user});

  final Product product;
  final User? user;

  @override
  State<MovementScreen> createState() => _MovementScreenState();
}

class _MovementScreenState extends State<MovementScreen>
    with NotificationMixin<MovementScreen> {
  MovementTypeFilter _typeFilter = MovementTypeFilter.all;
  DateTime? _dateStart;
  DateTime? _dateEnd;

  @override
  void initState() {
    super.initState();
    context.read<MovementBloc>().add(MovementInit(widget.product.id));
  }

  bool get _isAdmin => widget.user?.isAdmin ?? false;

  // ── Filtre ────────────────────────────────────

  List<Movement> _applyFilters(List<Movement> movements) {
    var list = movements;

    if (_typeFilter != MovementTypeFilter.all) {
      final key = _typeFilter == MovementTypeFilter.entry ? 'entr' : 'sort';
      list = list.where((m) => m.type.toLowerCase().contains(key)).toList();
    }

    if (_dateStart != null) {
      list = list.where((m) => !m.date.isBefore(_dateStart!)).toList();
    }
    if (_dateEnd != null) {
      final end =
          DateTime(_dateEnd!.year, _dateEnd!.month, _dateEnd!.day, 23, 59, 59);
      list = list.where((m) => !m.date.isAfter(end)).toList();
    }

    return list;
  }

  void _resetFilters() {
    setState(() {
      _typeFilter = MovementTypeFilter.all;
      _dateStart = null;
      _dateEnd = null;
    });
  }

  // ── Historique de stock ───────────────────────

  /// Calcule le stock avant/après pour chaque mouvement.
  /// Travaille à rebours depuis le stock courant.
  Map<int, ({int before, int after})> _computeStockHistory(
      List<Movement> movements, int currentStock) {
    final sorted = [...movements]..sort((a, b) => b.date.compareTo(a.date));
    final result = <int, ({int before, int after})>{};
    int stock = currentStock;
    for (final m in sorted) {
      final after = stock;
      final isEntry = m.type.toLowerCase().contains('entr');
      final before = isEntry ? stock - m.quantity : stock + m.quantity;
      result[m.id] = (before: before, after: after);
      stock = before;
    }
    return result;
  }

  // ── Date picker helper ────────────────────────

  Future<void> _pickDate(bool isStart) async {
    final initial = isStart
        ? (_dateStart ?? DateTime.now())
        : (_dateEnd ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => isStart ? _dateStart = picked : _dateEnd = picked);
    }
  }

  // ── Dialogs ───────────────────────────────────

  void _showDeleteDialog(Movement movement) {
    showDialog(
      context: context,
      builder: (_) => _DeleteDialog(
        movement: movement,
        onConfirm: () =>
            context.read<MovementBloc>().add(MovementDelete(movement.id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MovementBloc, MovementState>(
      listener: (context, state) {
        if (state is MovementError) showError(state.message);
        if (state is MovementExported) showSuccess('Fichier Excel créé avec succès');
        if (state is MovementDeleted) showSuccess('Mouvement supprimé avec succès');
        if (state is MovementCreated) showSuccess('Mouvement ajouté avec succès');
      },
      child: BlocBuilder<MovementBloc, MovementState>(
        builder: (context, state) {
          final allMovements =
              state is MovementLoaded ? state.movements : <Movement>[];
          final product =
              state is MovementLoaded ? state.product : widget.product;
          final isLoading = state is MovementLoading;
          final isExporting = state is MovementExporting;
          final filtered = _applyFilters(allMovements);
          final stockHistory =
              _computeStockHistory(allMovements, product.quantity);

          return BaseFormLayout(
            title: 'Mouvements de stock',
            subtitle: _buildSubtitle(allMovements.length, filtered.length),
            icon: FontAwesomeIcons.dolly,
            width: 980,
            actions: [
              ActionButton(
                label: 'Mouvement',
                icon: FontAwesomeIcons.truckRampBox,
                variant: ActionButtonVariant.success,
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => MovementActionForm(product: product),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ActionButton(
                label: isExporting ? 'Export...' : 'Exporter',
                icon: FontAwesomeIcons.fileExcel,
                variant: ActionButtonVariant.outlined,
                isLoading: isExporting,
                onPressed: () {
                  if (allMovements.isEmpty || isExporting) return;
                  context
                      .read<MovementBloc>()
                      .add(MovementExport(product, allMovements));
                },
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Fiche produit ──
                _ProductInfoBar(product: product),
                const SizedBox(height: AppSpacing.md),

                // ── Filtres ──
                _buildFilterSection(),
                const SizedBox(height: AppSpacing.md),

                // ── Liste ──
                SizedBox(
                  height: 400,
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.accent))
                      : filtered.isEmpty
                          ? _buildEmptyState()
                          : SingleChildScrollView(
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (_, i) {
                                  final m = filtered[i];
                                  final h = stockHistory[m.id];
                                  return _MovementCard(
                                    movement: m,
                                    stockBefore: h?.before,
                                    stockAfter: h?.after,
                                    isAdmin: _isAdmin,
                                    onDelete: _showDeleteDialog,
                                  );
                                },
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

  String _buildSubtitle(int total, int shown) {
    if (shown != total) return '$shown / $total mouvement${total > 1 ? 's' : ''}';
    return '$total mouvement${total > 1 ? 's' : ''}';
  }

  // ── Filtres UI ────────────────────────────────

  Widget _buildFilterSection() {
    final hasDateFilter = _dateStart != null || _dateEnd != null;
    final hasAnyFilter = _typeFilter != MovementTypeFilter.all || hasDateFilter;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Ligne 1 : filtre par type ──
            Row(
              children: [
                _TypeChip(
                  label: 'Tous',
                  isActive: _typeFilter == MovementTypeFilter.all,
                  color: AppColors.accent,
                  onTap: () =>
                      setState(() => _typeFilter = MovementTypeFilter.all),
                ),
                const SizedBox(width: AppSpacing.sm),
                _TypeChip(
                  label: 'Entrées',
                  isActive: _typeFilter == MovementTypeFilter.entry,
                  color: AppColors.success,
                  icon: FontAwesomeIcons.arrowDown,
                  onTap: () =>
                      setState(() => _typeFilter = MovementTypeFilter.entry),
                ),
                const SizedBox(width: AppSpacing.sm),
                _TypeChip(
                  label: 'Sorties',
                  isActive: _typeFilter == MovementTypeFilter.exit,
                  color: AppColors.danger,
                  icon: FontAwesomeIcons.arrowUp,
                  onTap: () =>
                      setState(() => _typeFilter = MovementTypeFilter.exit),
                ),
                const Spacer(),
                if (hasAnyFilter)
                  TextButton.icon(
                    onPressed: _resetFilters,
                    icon: const Icon(FontAwesomeIcons.xmark,
                        size: 11, color: AppColors.textMuted),
                    label: const Text('Réinitialiser',
                        style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 11,
                            color: AppColors.textMuted)),
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.sm),

            // ── Ligne 2 : filtre par dates ──
            Row(
              children: [
                const Icon(FontAwesomeIcons.calendarDays,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: AppSpacing.sm),
                _DateButton(
                  label: 'Du',
                  date: _dateStart,
                  onTap: () => _pickDate(true),
                  onClear: _dateStart != null
                      ? () => setState(() => _dateStart = null)
                      : null,
                ),
                const SizedBox(width: AppSpacing.sm),
                _DateButton(
                  label: 'Au',
                  date: _dateEnd,
                  onTap: () => _pickDate(false),
                  onClear: _dateEnd != null
                      ? () => setState(() => _dateEnd = null)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(FontAwesomeIcons.boxOpen,
              size: 32, color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.md),
          Text('Aucun mouvement trouvé', style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppSpacing.xs),
          Text('Modifiez les filtres ou ajoutez un mouvement',
              style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TYPE CHIP
// ─────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
          decoration: BoxDecoration(
            color: isActive ? color.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
                color: isActive
                    ? color.withValues(alpha: 0.5)
                    : AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 10, color: isActive ? color : AppColors.textMuted),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? color : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DATE BUTTON
// ─────────────────────────────────────────────

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.date,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  String _format(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final hasDate = date != null;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: hasDate
                ? AppColors.accent.withValues(alpha: 0.1)
                : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: hasDate
                  ? AppColors.accent.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasDate ? '$label : ${_format(date!)}' : '$label : --/--/----',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    fontWeight: hasDate ? FontWeight.w600 : FontWeight.w400,
                    color: hasDate ? AppColors.accent : AppColors.textMuted,
                  ),
                ),
                if (onClear != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  GestureDetector(
                    onTap: onClear,
                    child: const Icon(FontAwesomeIcons.xmark,
                        size: 10, color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRODUCT INFO BAR
// ─────────────────────────────────────────────

class _ProductInfoBar extends StatelessWidget {
  const _ProductInfoBar({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: InfoCard(
                    title: 'Produit',
                    value: product.name,
                    icon: FontAwesomeIcons.tag),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  title: 'En stock',
                  value: '${product.quantity}',
                  icon: FontAwesomeIcons.box,
                  subtitle: 'unités',
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  title: 'Prix unitaire',
                  value: Convert.intToCurrency(product.price),
                  icon: FontAwesomeIcons.sackDollar,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MOVEMENT CARD
// ─────────────────────────────────────────────

class _MovementCard extends StatefulWidget {
  const _MovementCard({
    required this.movement,
    required this.isAdmin,
    required this.onDelete,
    this.stockBefore,
    this.stockAfter,
  });

  final Movement movement;
  final bool isAdmin;
  final ValueChanged<Movement> onDelete;
  final int? stockBefore;
  final int? stockAfter;

  @override
  State<_MovementCard> createState() => _MovementCardState();
}

class _MovementCardState extends State<_MovementCard> {
  bool _hovered = false;

  Movement get m => widget.movement;

  bool get _isEntree => m.type.toLowerCase().contains('entr');
  Color get _typeColor => _isEntree ? AppColors.success : AppColors.danger;
  Color get _typeBg => _typeColor.withValues(alpha: 0.10);
  IconData get _typeIcon =>
      _isEntree ? FontAwesomeIcons.arrowDown : FontAwesomeIcons.arrowUp;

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
              color: _hovered
                  ? _typeColor.withValues(alpha: 0.30)
                  : AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          child: Row(
            children: [
              // ── Type badge ──
              _TypeBadge(
                  label: m.type,
                  icon: _typeIcon,
                  color: _typeColor,
                  bgColor: _typeBg),
              const SizedBox(width: AppSpacing.md),

              // ── Quantité ──
              _MovementCell(
                label: 'Quantité',
                value: '${_isEntree ? '+' : '-'}${m.quantity}',
                valueColor: _typeColor,
                bold: true,
              ),
              const SizedBox(width: AppSpacing.md),

              // ── Stock avant → après ──
              if (widget.stockBefore != null && widget.stockAfter != null) ...[
                _StockFlowCell(
                  before: widget.stockBefore!,
                  after: widget.stockAfter!,
                  color: _typeColor,
                ),
                const SizedBox(width: AppSpacing.md),
              ],

              // ── Trajet ──
              Expanded(
                child: _RouteCell(
                    origin: m.origin, destination: m.destination),
              ),
              const SizedBox(width: AppSpacing.md),

              // ── Description ──
              _MovementCell(label: 'Motif', value: m.description),
              const SizedBox(width: AppSpacing.md),

              // ── Date ──
              _MovementCell(label: 'Date', value: _formatDate(m.date)),

              // ── Supprimer (admin) ──
              if (widget.isAdmin) ...[
                const SizedBox(width: AppSpacing.md),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: _hovered ? 1.0 : 0.0,
                  child: GestureDetector(
                    onTap: () => widget.onDelete(m),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(7),
                        child: Icon(FontAwesomeIcons.trash,
                            size: 12, color: AppColors.danger),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ─────────────────────────────────────────────
//  STOCK FLOW CELL  (avant → après)
// ─────────────────────────────────────────────

class _StockFlowCell extends StatelessWidget {
  const _StockFlowCell(
      {required this.before, required this.after, required this.color});
  final int before;
  final int after;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'STOCK',
          style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$before',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(FontAwesomeIcons.arrowRight,
                  size: 8, color: AppColors.textMuted),
            ),
            Text(
              '$after',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  TYPE BADGE
// ─────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  const _TypeBadge(
      {required this.label,
      required this.icon,
      required this.color,
      required this.bgColor});

  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ROUTE CELL
// ─────────────────────────────────────────────

class _RouteCell extends StatelessWidget {
  const _RouteCell({required this.origin, required this.destination});
  final String origin;
  final String destination;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TRAJET',
          style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: _routeLabel(origin)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(FontAwesomeIcons.arrowRight,
                  size: 9, color: AppColors.textMuted),
            ),
            Flexible(child: _routeLabel(destination)),
          ],
        ),
      ],
    );
  }

  Widget _routeLabel(String value) => Text(
        value,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary),
      );
}

// ─────────────────────────────────────────────
//  MOVEMENT CELL
// ─────────────────────────────────────────────

class _MovementCell extends StatelessWidget {
  const _MovementCell(
      {required this.label,
      required this.value,
      this.valueColor,
      this.bold = false});

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  DELETE DIALOG
// ─────────────────────────────────────────────

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.movement, required this.onConfirm});

  final Movement movement;
  final VoidCallback onConfirm;

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: const Row(
        children: [
          Icon(FontAwesomeIcons.triangleExclamation,
              size: 16, color: AppColors.danger),
          SizedBox(width: AppSpacing.sm),
          Text(
            'Confirmer la suppression',
            style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary),
          ),
        ],
      ),
      content: Text(
        'Supprimer le mouvement du ${_formatDate(movement.date)} ?\n'
        'Le stock sera ajusté en conséquence.',
        style: const TextStyle(
            fontFamily: 'Sora', fontSize: 13, color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler',
              style: TextStyle(fontFamily: 'Sora', color: AppColors.textMuted)),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          icon: const Icon(FontAwesomeIcons.trash, size: 12),
          label: const Text('Supprimer',
              style: TextStyle(fontFamily: 'Sora')),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md)),
          ),
        ),
      ],
    );
  }
}
