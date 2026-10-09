import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

// ─────────────────────────────────────────────
//  APP TABLE COLUMN
// ─────────────────────────────────────────────

/// Définit une colonne : label affiché en en-tête, proportion flex,
/// et builder qui construit la cellule pour chaque élément.
class AppTableColumn<T> {
  const AppTableColumn({required this.label, required this.flex, required this.cellBuilder});

  final String label;
  final int flex;
  final Widget Function(T item) cellBuilder;
}

// ─────────────────────────────────────────────
//  APP TABLE
// ─────────────────────────────────────────────

/// Table générique avec en-tête, lignes hover, état vide et état chargement.
///
/// Usage :
/// ```dart
/// AppTable<Product>(
///   columns: [
///     AppTableColumn(label: 'Nom', flex: 4, cellBuilder: (p) => Text(p.name)),
///     AppTableColumn(label: 'Prix', flex: 2, cellBuilder: (p) => Text('${p.price}')),
///   ],
///   items: products,
///   actionsBuilder: (p) => [
///     AppTableAction(icon: Icons.edit_outlined, hoverColor: AppColors.accent, onTap: () {}),
///   ],
/// )
/// ```
class AppTable<T> extends StatelessWidget {
  const AppTable({
    super.key,
    required this.columns,
    required this.items,
    this.isLoading = false,
    this.emptyIcon = Icons.table_rows_outlined,
    this.emptyTitle,
    this.emptySubtitle,
    this.emptyAction,
    this.actionsBuilder,
    this.onRowTap,
    this.selectedItem,
    this.actionsWidth = 72.0,
    this.rowHeight = 50.0,
  });

  final List<AppTableColumn<T>> columns;
  final List<T> items;

  /// Affiche un spinner à la place du corps.
  final bool isLoading;

  /// Icône de l'état vide.
  final IconData emptyIcon;

  /// Titre de l'état vide (défaut : AppTexts.noData).
  final String? emptyTitle;

  /// Sous-titre optionnel de l'état vide.
  final String? emptySubtitle;

  /// Widget d'action affiché sous le message vide (ex : bouton "Ajouter").
  final Widget? emptyAction;

  /// Builder renvoyant les widgets d'action de fin de ligne ([AppTableAction]).
  final List<Widget> Function(T item)? actionsBuilder;

  /// Callback au clic sur une ligne (active le curseur pointer).
  final void Function(T item)? onRowTap;

  /// Élément actuellement sélectionné — sa ligne reste mise en évidence.
  final T? selectedItem;

  /// Largeur réservée à la colonne d'actions. Défaut : 72.
  final double actionsWidth;

  /// Hauteur de chaque ligne. Défaut : 50.
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          children: [
            _AppTableHeader<T>(columns: columns, actionsWidth: actionsWidth, hasActions: actionsBuilder != null),
            const Divider(height: 1, thickness: 1),
            Expanded(
              child: _AppTableBody<T>(
                columns: columns,
                items: items,
                isLoading: isLoading,
                emptyIcon: emptyIcon,
                emptyTitle: emptyTitle,
                emptySubtitle: emptySubtitle,
                emptyAction: emptyAction,
                actionsBuilder: actionsBuilder,
                actionsWidth: actionsWidth,
                rowHeight: rowHeight,
                onRowTap: onRowTap,
                selectedItem: selectedItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _AppTableHeader<T> extends StatelessWidget {
  const _AppTableHeader({required this.columns, required this.actionsWidth, required this.hasActions});

  final List<AppTableColumn<T>> columns;
  final double actionsWidth;
  final bool hasActions;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      color: AppColors.bgElevated,
      // +3 pour aligner avec la barre d'accent de 3px des lignes
      padding: const EdgeInsets.only(left: AppSpacing.lg + 3, right: AppSpacing.lg),
      child: Row(
        children: [
          for (int i = 0; i < columns.length; i++) ...[
            if (i > 0 && columns.length > 1) const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: columns[i].flex,
              child: Text(
                columns[i].label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
          if (hasActions) SizedBox(width: actionsWidth),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BODY
// ─────────────────────────────────────────────

class _AppTableBody<T> extends StatelessWidget {
  const _AppTableBody({
    required this.columns,
    required this.items,
    required this.isLoading,
    required this.emptyIcon,
    required this.actionsWidth,
    required this.rowHeight,
    this.emptyTitle,
    this.emptySubtitle,
    this.emptyAction,
    this.actionsBuilder,
    this.onRowTap,
    this.selectedItem,
  });

  final List<AppTableColumn<T>> columns;
  final List<T> items;
  final bool isLoading;
  final IconData emptyIcon;
  final String? emptyTitle;
  final String? emptySubtitle;
  final Widget? emptyAction;
  final List<Widget> Function(T item)? actionsBuilder;
  final double actionsWidth;
  final double rowHeight;
  final void Function(T item)? onRowTap;
  final T? selectedItem;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return _AppTableEmptyState(
        icon: emptyIcon,
        title: emptyTitle ?? AppTexts.noData,
        subtitle: emptySubtitle,
        action: emptyAction,
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1),
      itemBuilder: (_, i) => _AppTableRow<T>(
        item: items[i],
        columns: columns,
        actionsBuilder: actionsBuilder,
        actionsWidth: actionsWidth,
        rowHeight: rowHeight,
        onTap: onRowTap != null ? () => onRowTap!(items[i]) : null,
        isSelected: selectedItem == items[i],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ROW
// ─────────────────────────────────────────────

class _AppTableRow<T> extends StatefulWidget {
  const _AppTableRow({
    required this.item,
    required this.columns,
    required this.actionsWidth,
    required this.rowHeight,
    this.actionsBuilder,
    this.onTap,
    this.isSelected = false,
  });

  final T item;
  final List<AppTableColumn<T>> columns;
  final List<Widget> Function(T item)? actionsBuilder;
  final double actionsWidth;
  final double rowHeight;
  final VoidCallback? onTap;
  final bool isSelected;

  @override
  State<_AppTableRow<T>> createState() => _AppTableRowState<T>();
}

class _AppTableRowState<T> extends State<_AppTableRow<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final actions = widget.actionsBuilder?.call(widget.item);

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              height: widget.rowHeight,
              color: (widget.isSelected || _hovered) ? AppColors.bgElevated : AppColors.bgSurface,
              padding: const EdgeInsets.only(left: AppSpacing.lg + 3, right: AppSpacing.lg),
              child: Row(
                children: [
                  for (int i = 0; i < widget.columns.length; i++) ...[
                    if (i > 0 && widget.columns.length > 1) const SizedBox(width: AppSpacing.sm),
                    Expanded(flex: widget.columns[i].flex, child: widget.columns[i].cellBuilder(widget.item)),
                  ],
                  if (actions != null)
                    SizedBox(
                      width: widget.actionsWidth,
                      child: Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
                    ),
                ],
              ),
            ),
            // Barre d'accent gauche
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 3,
                color: (widget.isSelected || _hovered) ? AppColors.accent : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  EMPTY STATE
// ─────────────────────────────────────────────

class _AppTableEmptyState extends StatelessWidget {
  const _AppTableEmptyState({required this.icon, required this.title, this.subtitle, this.action});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 26, color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: AppTextStyles.h3),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle!, style: AppTextStyles.bodySm),
          ],
          if (action != null) ...[const SizedBox(height: AppSpacing.xl), action!],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  APP TABLE ACTION
// ─────────────────────────────────────────────

/// Bouton d'action hover-aware pour les colonnes d'actions d'AppTable.
///
/// Usage dans actionsBuilder :
/// ```dart
/// actionsBuilder: (item) => [
///   AppTableAction(
///     icon: Icons.edit_outlined,
///     hoverColor: AppColors.accent,
///     onTap: () => _edit(item),
///   ),
/// ],
/// ```
class AppTableAction extends StatefulWidget {
  const AppTableAction({super.key, required this.icon, required this.hoverColor, required this.onTap, this.tooltip});

  /// Côté du bouton ; à utiliser pour un emplacement vide qui garde les actions alignées.
  static const double size = 30;

  final IconData icon;
  final Color hoverColor;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  State<AppTableAction> createState() => _AppTableActionState();
}

class _AppTableActionState extends State<AppTableAction> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _hovered || _focused;
    // Focusable au clavier : Tab pour le focus, Entrée ou Espace pour déclencher.
    final btn = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: AppTableAction.size,
          height: AppTableAction.size,
          decoration: BoxDecoration(
            color: highlighted ? widget.hoverColor.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            // Bordure transparente hors focus : la taille du bouton ne change pas.
            border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
          ),
          child: Icon(widget.icon, size: 16, color: highlighted ? widget.hoverColor : AppColors.textMuted),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}
