import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

// ─────────────────────────────────────────────
//  COLUMN WIDTH
// ─────────────────────────────────────────────

/// Largeur d'une colonne : fixe, ajustée au contenu, ou part de la largeur restante.
///
/// Répartition : les colonnes fixes, puis les intrinsèques (mesurées), puis le reste partagé entre les
/// flexibles selon leur poids. Sur un écran trop étroit, seules les flexibles rétrécissent (jusqu'à 0).
sealed class AppColumnWidth {
  const AppColumnWidth();

  /// Largeur fixe en pixels (statut, date, quantité).
  const factory AppColumnWidth.fixed(double width) = AppFixedColumnWidth;

  /// Largeur du contenu le plus large (en-tête et [AppTable.intrinsicSampleSize] premières lignes),
  /// bornée par [min] et [max] ; au-delà de [max], le contenu est coupé. Les cellules d'une telle
  /// colonne ne doivent pas utiliser `Expanded` : elles sont mesurées sans contrainte de largeur.
  const factory AppColumnWidth.intrinsic({double min, double? max}) = AppIntrinsicColumnWidth;

  /// Part de la largeur restante, proportionnelle à [flex] (nom, description).
  const factory AppColumnWidth.flex([int flex]) = AppFlexColumnWidth;
}

final class AppFixedColumnWidth extends AppColumnWidth {
  const AppFixedColumnWidth(this.width);

  final double width;
}

final class AppIntrinsicColumnWidth extends AppColumnWidth {
  const AppIntrinsicColumnWidth({this.min = 0, this.max});

  final double min;
  final double? max;

  double clamp(double measured) {
    final upper = max;
    return upper == null ? (measured < min ? min : measured) : measured.clamp(min, upper);
  }
}

final class AppFlexColumnWidth extends AppColumnWidth {
  const AppFlexColumnWidth([this.flex = 1]);

  final int flex;
}

// ─────────────────────────────────────────────
//  APP TABLE COLUMN
// ─────────────────────────────────────────────

/// Définit une colonne : label affiché en en-tête, largeur, et builder qui construit la cellule pour
/// chaque élément. [flex] est un raccourci de `width: AppColumnWidth.flex(flex)` (l'un ou l'autre).
class AppTableColumn<T> {
  const AppTableColumn({
    required this.label,
    required this.cellBuilder,
    int? flex,
    AppColumnWidth? width,
    this.alignment,
    this.sortKey,
  }) : assert(flex == null || width == null, 'flex ou width, pas les deux'),
       _flex = flex,
       _width = width;

  final String label;
  final Widget Function(T item) cellBuilder;

  /// Valeur comparée pour trier sur cette colonne (date, montant, nom…) ; colonne triable si renseigné :
  /// un clic sur l'en-tête trie par ordre croissant, un second l'inverse.
  final Comparable<Object?> Function(T item)? sortKey;

  /// Alignement de la cellule et de l'en-tête dans la colonne (ex. `Alignment.centerRight` pour un
  /// montant) ; sans lui, la cellule occupe toute la largeur. Une cellule alignée ne doit pas s'étirer
  /// elle-même (pas d'`Align` ni d'`Expanded` à l'intérieur).
  final Alignment? alignment;
  final int? _flex;
  final AppColumnWidth? _width;

  AppColumnWidth get width => _width ?? AppColumnWidth.flex(_flex ?? 1);
}

/// Largeurs en pixels des colonnes, dans l'ordre, pour une largeur de contenu [available] (hors
/// marges, espaces entre colonnes et colonne d'actions). [measured] : largeur mesurée de chaque colonne
/// intrinsèque (index → largeur), 0 tant qu'elle n'est pas mesurée.
List<double> resolveColumnWidths(List<AppColumnWidth> widths, double available, Map<int, double> measured) {
  final resolved = List<double>.filled(widths.length, 0);
  var used = 0.0;
  var totalFlex = 0;
  for (var i = 0; i < widths.length; i++) {
    switch (widths[i]) {
      case AppFixedColumnWidth(:final width):
        resolved[i] = width;
        used += width;
      case final AppIntrinsicColumnWidth w:
        resolved[i] = w.clamp(measured[i] ?? 0);
        used += resolved[i];
      case AppFlexColumnWidth(:final flex):
        totalFlex += flex;
    }
  }
  final remaining = available - used > 0 ? available - used : 0.0;
  for (var i = 0; i < widths.length; i++) {
    if (widths[i] case AppFlexColumnWidth(:final flex)) {
      resolved[i] = totalFlex == 0 ? 0 : remaining * flex / totalFlex;
    }
  }
  return resolved;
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
///     AppTableColumn(label: 'Nom', width: AppColumnWidth.flex(4), cellBuilder: (p) => Text(p.name)),
///     AppTableColumn(label: 'Prix', width: AppColumnWidth.intrinsic(max: 160), cellBuilder: (p) => Text('${p.price}')),
///   ],
///   items: products,
///   actionsBuilder: (p) => [
///     AppTableAction(icon: Icons.edit_outlined, hoverColor: AppColors.accent, onTap: () {}),
///   ],
/// )
/// ```
class AppTable<T> extends StatefulWidget {
  const AppTable({
    super.key,
    required this.columns,
    required this.items,
    this.isLoading = false,
    this.error,
    this.onRetry,
    this.emptyIcon = Icons.table_rows_outlined,
    this.emptyTitle,
    this.emptySubtitle,
    this.emptyAction,
    this.isFiltered = false,
    this.onClearFilters,
    this.actionsBuilder,
    this.onRowTap,
    this.selectedItem,
    this.itemKey,
    this.actionsWidth = 72.0,
    this.rowHeight = 50.0,
    this.compact = false,
  });

  /// Lignes mesurées pour les colonnes intrinsèques (avec l'en-tête).
  static const int intrinsicSampleSize = 50;

  final List<AppTableColumn<T>> columns;
  final List<T> items;

  /// Affiche un spinner à la place du corps.
  final bool isLoading;

  /// Message d'un échec de chargement : affiché avec « Réessayer » ([onRetry]) s'il n'y a pas de lignes
  /// précédentes à montrer ; sinon les lignes restent (l'écran signale l'échec, ex. une création refusée).
  final String? error;

  /// Relance le chargement depuis l'état d'erreur.
  final VoidCallback? onRetry;

  /// Icône de l'état vide.
  final IconData emptyIcon;

  /// Titre de l'état vide (défaut : AppTexts.noData).
  final String? emptyTitle;

  /// Sous-titre optionnel de l'état vide.
  final String? emptySubtitle;

  /// Widget d'action affiché sous le message vide (ex : bouton "Ajouter").
  final Widget? emptyAction;

  /// Une recherche ou un filtre est actif : une liste vide affiche « Aucun résultat » (et non l'état vide
  /// de [emptyTitle]), avec [onClearFilters] en bouton s'il est renseigné.
  final bool isFiltered;
  final VoidCallback? onClearFilters;

  /// Builder renvoyant les widgets d'action de fin de ligne ([AppTableAction]).
  final List<Widget> Function(T item)? actionsBuilder;

  /// Callback au clic sur une ligne (active le curseur pointer).
  final void Function(T item)? onRowTap;

  /// Élément actuellement sélectionné — sa ligne reste mise en évidence.
  final T? selectedItem;

  /// Identifiant d'un élément (ex. `(s) => s.id`) : la sélection est reconnue même si l'élément a changé
  /// (paiement ajouté…). Sans lui, comparaison par égalité.
  final Object? Function(T item)? itemKey;

  /// Largeur réservée à la colonne d'actions. Défaut : 72.
  final double actionsWidth;

  /// Hauteur minimale de chaque ligne (une cellule plus haute l'agrandit). Défaut : 50.
  final double rowHeight;

  /// Variante de panneau de détail : sans cadre, ombre ni coins arrondis, en-tête plus bas (36). À
  /// associer à un [rowHeight] réduit (ex. 40).
  final bool compact;

  @override
  State<AppTable<T>> createState() => _AppTableState<T>();
}

class _AppTableState<T> extends State<AppTable<T>> {
  // Largeur mesurée de chaque colonne intrinsèque (index → largeur), relue après chaque image.
  Map<int, double> _measured = const {};
  final Map<int, GlobalKey> _measureKeys = {};

  // Dernières lignes reçues hors chargement : restent affichées pendant un rechargement (les écrans
  // passent souvent une liste vide tant que leur état est « chargement »).
  List<T>? _lastLoaded;

  // Tri choisi par un clic sur un en-tête : index de la colonne (null : ordre reçu) et sens.
  int? _sortColumn;
  bool _ascending = true;

  void _toggleSort(int column) => setState(() {
    _ascending = _sortColumn == column ? !_ascending : true;
    _sortColumn = column;
  });

  /// [items] triés selon la colonne choisie (copie : la liste de l'écran n'est pas modifiée).
  List<T> _sorted(List<T> items) {
    final column = _sortColumn;
    final key = column != null && column < widget.columns.length ? widget.columns[column].sortKey : null;
    if (key == null) return items;
    final sorted = [...items]..sort((a, b) => key(a).compareTo(key(b)));
    return _ascending ? sorted : sorted.reversed.toList();
  }

  List<int> get _intrinsicIndexes => [
    for (var i = 0; i < widget.columns.length; i++)
      if (widget.columns[i].width is AppIntrinsicColumnWidth) i,
  ];

  /// Relit la largeur des colonnes intrinsèques une fois l'image dessinée ; ne reconstruit que si elle a
  /// changé (pas de boucle).
  void _readMeasures() {
    if (!mounted) return;
    final next = <int, double>{
      for (final MapEntry(key: i, value: key) in _measureKeys.entries)
        if (key.currentContext?.size case final size?) i: size.width,
    };
    final changed = next.length != _measured.length || next.entries.any((e) => _measured[e.key] != e.value);
    if (changed) setState(() => _measured = next);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    // En erreur, l'écran passe souvent une liste vide : les dernières lignes ne sont pas écrasées.
    if (!w.isLoading && w.error == null) _lastLoaded = w.items;
    final previous = _lastLoaded;
    final hasPrevious = previous != null && previous.isNotEmpty;
    // Rechargement : lignes précédentes sous une barre de progression ; premier chargement : spinner.
    final refreshing = w.isLoading && hasPrevious;
    final keepPrevious = refreshing || (w.error != null && hasPrevious);
    final items = keepPrevious ? previous : w.items;
    final error = w.error != null && !hasPrevious ? w.error : null;
    final intrinsic = _intrinsicIndexes;
    _measureKeys.removeWhere((i, _) => !intrinsic.contains(i));
    if (intrinsic.isNotEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => _readMeasures());

    // Cellule intrinsèque : largeur naturelle plafonnée à max (au-delà, « … »), coupée à celle de la
    // colonne. La mesure arrive une image plus tard (première image, liste changée) : en attendant, le
    // contenu est coupé plutôt qu'un débordement signalé comme une erreur.
    final columns = [
      for (final c in w.columns)
        if (c.width case final AppIntrinsicColumnWidth width)
          AppTableColumn<T>(
            label: c.label,
            width: width,
            alignment: c.alignment,
            sortKey: c.sortKey,
            // Libre en largeur seulement (la hauteur de ligne n'est plus bornée) ; le surplus est coupé.
            cellBuilder: (item) => UnconstrainedBox(
              constrainedAxis: Axis.vertical,
              alignment: c.alignment ?? Alignment.centerLeft,
              clipBehavior: Clip.hardEdge,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width.max ?? double.infinity),
                child: c.cellBuilder(item),
              ),
            ),
          )
        else
          c,
    ];

    final content = LayoutBuilder(
          builder: (context, constraints) {
            final widths = _widthsFor(constraints.maxWidth);
            return Column(
              children: [
                _AppTableHeader<T>(
                  columns: columns,
                  widths: widths,
                  actionsWidth: w.actionsWidth,
                  hasActions: w.actionsBuilder != null,
                  sortColumn: _sortColumn,
                  ascending: _ascending,
                  onSort: _toggleSort,
                  height: w.compact ? 36 : 40,
                ),
                const Divider(height: 1, thickness: 1),
                Expanded(
                  child: _AppTableBody<T>(
                    columns: columns,
                    widths: widths,
                    items: _sorted(items),
                    isLoading: w.isLoading && !refreshing,
                    refreshing: refreshing,
                    error: error,
                    onRetry: w.onRetry,
                    emptyIcon: w.emptyIcon,
                    emptyTitle: w.emptyTitle,
                    emptySubtitle: w.emptySubtitle,
                    emptyAction: w.emptyAction,
                    isFiltered: w.isFiltered,
                    onClearFilters: w.onClearFilters,
                    actionsBuilder: w.actionsBuilder,
                    actionsWidth: w.actionsWidth,
                    rowHeight: w.rowHeight,
                    onRowTap: w.onRowTap,
                    selectedItem: w.selectedItem,
                    itemKey: w.itemKey,
                  ),
                ),
              ],
            );
          },
        );

    // Compact (panneau de détail) : sans cadre ni ombre, le panneau fournit déjà le fond et la bordure.
    final table = w.compact
        ? content
        : Container(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: ClipRRect(borderRadius: BorderRadius.circular(AppRadius.lg), child: content),
          );

    if (intrinsic.isEmpty) return table;
    // La table garde les contraintes du parent et donne sa taille à la pile ; la mesure, positionnée,
    // est mise en page sans contrainte et ni dessinée ni touchable (Offstage de taille nulle).
    return Stack(
      fit: StackFit.passthrough,
      children: [table, Positioned(left: 0, top: 0, child: _buildMeasure(intrinsic))],
    );
  }

  /// Largeurs des colonnes pour une table de largeur [tableWidth] : retire les marges des lignes, les
  /// espaces entre colonnes et la colonne d'actions.
  List<double> _widthsFor(double tableWidth) {
    final w = widget;
    final gaps = w.columns.length > 1 ? (w.columns.length - 1) * AppSpacing.sm : 0.0;
    final actions = w.actionsBuilder != null ? w.actionsWidth : 0.0;
    final available = tableWidth - _rowPadding.horizontal - gaps - actions;
    return resolveColumnWidths([for (final c in w.columns) c.width], available, _measured);
  }

  /// Colonnes intrinsèques rendues hors écran, sans contrainte de largeur : en-tête et premières lignes.
  Widget _buildMeasure(List<int> intrinsic) {
    final sample = (widget.isLoading ? _lastLoaded ?? widget.items : widget.items).take(AppTable.intrinsicSampleSize);
    // Enfant positionné de la pile : contraintes illimitées dans les deux sens.
    return Offstage(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final i in intrinsic)
            IntrinsicWidth(
              key: _measureKeys.putIfAbsent(i, GlobalKey.new),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeaderLabel(widget.columns[i].label),
                  for (final item in sample) widget.columns[i].cellBuilder(item),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Marges horizontales de l'en-tête et des lignes : +3 à gauche pour la barre d'accent de 3px.
const _rowPadding = EdgeInsets.only(left: AppSpacing.lg + 3, right: AppSpacing.lg);

/// Cellules d'une ligne (ou de l'en-tête) aux largeurs [widths], alignées selon [alignments] (null :
/// toute la largeur), coupées au-delà de leur largeur.
List<Widget> _cells(List<Widget> cells, List<double> widths, List<Alignment?> alignments) => [
  for (var i = 0; i < cells.length; i++) ...[
    if (i > 0) const SizedBox(width: AppSpacing.sm),
    SizedBox(
      width: widths[i],
      child: ClipRect(
        child: switch (alignments[i]) {
          final alignment? => Align(alignment: alignment, child: cells[i]),
          null => cells[i],
        },
      ),
    ),
  ],
];

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _HeaderLabel extends StatelessWidget {
  const _HeaderLabel(this.label, {this.color = AppColors.textMuted});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.columnLabel.copyWith(color: color),
    );
  }
}

enum _SortDirection { up, down }

/// En-tête d'une colonne triable : cliquable (souris, Tab puis Entrée ou Espace), flèche du sens actif.
class _SortableHeaderLabel extends StatefulWidget {
  const _SortableHeaderLabel({required this.label, required this.direction, required this.onTap});

  final String label;

  /// Sens du tri sur cette colonne ; null si le tableau est trié sur une autre (ou pas trié).
  final _SortDirection? direction;
  final VoidCallback onTap;

  @override
  State<_SortableHeaderLabel> createState() => _SortableHeaderLabelState();
}

class _SortableHeaderLabelState extends State<_SortableHeaderLabel> {
  bool _highlighted = false;

  @override
  Widget build(BuildContext context) {
    final direction = widget.direction;
    final color = direction != null || _highlighted ? AppColors.accent : AppColors.textMuted;
    final header = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _highlighted = v),
      onShowFocusHighlight: (v) => setState(() => _highlighted = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: _HeaderLabel(widget.label, color: color)),
            const SizedBox(width: 2),
            Icon(
              switch (direction) {
                _SortDirection.up => Icons.arrow_upward_rounded,
                _SortDirection.down => Icons.arrow_downward_rounded,
                null => Icons.unfold_more_rounded,
              },
              size: 12,
              color: color,
            ),
          ],
        ),
      ),
    );

    // Lecteur d'écran : bouton de tri, avec le sens actif (la flèche seule n'est pas lue).
    return Semantics(
      button: true,
      value: switch (direction) {
        _SortDirection.up => AppTexts.tableSortedAscending,
        _SortDirection.down => AppTexts.tableSortedDescending,
        null => null,
      },
      child: header,
    );
  }
}

class _AppTableHeader<T> extends StatelessWidget {
  const _AppTableHeader({
    required this.columns,
    required this.widths,
    required this.actionsWidth,
    required this.hasActions,
    required this.sortColumn,
    required this.ascending,
    required this.onSort,
    required this.height,
  });

  final List<AppTableColumn<T>> columns;
  final List<double> widths;
  final double actionsWidth;
  final bool hasActions;
  final int? sortColumn;
  final bool ascending;
  final ValueChanged<int> onSort;
  final double height;

  @override
  Widget build(BuildContext context) {
    final labels = [
      for (var i = 0; i < columns.length; i++)
        columns[i].sortKey == null
            ? _HeaderLabel(columns[i].label)
            : _SortableHeaderLabel(
                label: columns[i].label,
                direction: sortColumn == i ? (ascending ? _SortDirection.up : _SortDirection.down) : null,
                onTap: () => onSort(i),
              ),
    ];
    return Container(
      height: height,
      color: AppColors.bgElevated,
      padding: _rowPadding,
      child: Row(
        children: [
          ..._cells(labels, widths, [for (final c in columns) c.alignment]),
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
    required this.widths,
    required this.items,
    required this.isLoading,
    required this.refreshing,
    required this.emptyIcon,
    required this.actionsWidth,
    required this.rowHeight,
    this.error,
    this.onRetry,
    this.emptyTitle,
    this.emptySubtitle,
    this.emptyAction,
    this.isFiltered = false,
    this.onClearFilters,
    this.actionsBuilder,
    this.onRowTap,
    this.selectedItem,
    this.itemKey,
  });

  final List<AppTableColumn<T>> columns;
  final List<double> widths;
  final List<T> items;
  final bool isLoading;

  /// Rechargement : [items] (les précédentes) restent affichées sous une barre de progression.
  final bool refreshing;

  /// Échec de chargement sans lignes à montrer : message et « Réessayer ».
  final String? error;
  final VoidCallback? onRetry;
  final IconData emptyIcon;
  final String? emptyTitle;
  final String? emptySubtitle;
  final Widget? emptyAction;
  final bool isFiltered;
  final VoidCallback? onClearFilters;
  final List<Widget> Function(T item)? actionsBuilder;
  final double actionsWidth;
  final double rowHeight;
  final void Function(T item)? onRowTap;
  final T? selectedItem;
  final Object? Function(T item)? itemKey;

  bool _isSelected(T item) {
    final selected = selectedItem;
    if (selected == null) return false;
    final key = itemKey;
    return key == null ? selected == item : key(selected) == key(item);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error case final message?) {
      return _AppTableErrorState(message: message, onRetry: onRetry);
    }

    if (items.isEmpty && isFiltered) {
      final clear = onClearFilters;
      return _AppTableEmptyState(
        icon: Icons.search_off_rounded,
        title: AppTexts.tableNoResults,
        subtitle: AppTexts.tableNoResultsHint,
        action: clear == null ? null : TextButton(onPressed: clear, child: const Text(AppTexts.tableClearFilters)),
      );
    }

    if (items.isEmpty) {
      return _AppTableEmptyState(
        icon: emptyIcon,
        title: emptyTitle ?? AppTexts.noData,
        subtitle: emptySubtitle,
        action: emptyAction,
      );
    }

    // Même arbre avec ou sans barre : la liste n'est pas recréée, sa position de défilement reste.
    return Column(
      children: [
        SizedBox(height: 2, child: refreshing ? const LinearProgressIndicator() : null),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1),
            itemBuilder: (_, i) => _AppTableRow<T>(
              item: items[i],
              columns: columns,
              widths: widths,
              actionsBuilder: actionsBuilder,
              actionsWidth: actionsWidth,
              rowHeight: rowHeight,
              onTap: onRowTap != null ? () => onRowTap!(items[i]) : null,
              isSelected: _isSelected(items[i]),
            ),
          ),
        ),
      ],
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
    required this.widths,
    required this.actionsWidth,
    required this.rowHeight,
    this.actionsBuilder,
    this.onTap,
    this.isSelected = false,
  });

  final T item;
  final List<AppTableColumn<T>> columns;
  final List<double> widths;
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
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final actions = widget.actionsBuilder?.call(widget.item);
    final onTap = widget.onTap;
    final selected = widget.isSelected;
    // Sélection : fond accent et barre, toujours visibles ; survol et focus : fond éclairci (le focus a
    // en plus son contour) — la ligne ouverte reste reconnaissable quand la souris passe sur d'autres.
    final Color background;
    if (selected) {
      background = AppColors.accentSoft;
    } else if (_hovered || _focused) {
      background = AppColors.bgElevated;
    } else {
      background = AppColors.bgSurface;
    }

    // Ligne cliquable focusable : Tab pour le focus, flèches haut / bas d'une ligne à l'autre
    // (déplacement directionnel), Entrée ou Espace pour l'activer.
    // Survol pour toutes les lignes (le détecteur ne le signale que s'il est actif).
    final row = MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        enabled: onTap != null,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {if (onTap != null) ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap())},
        child: GestureDetector(
          onTap: onTap,
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                // Hauteur minimale : une cellule sur deux lignes agrandit la ligne au lieu d'être rognée.
                constraints: BoxConstraints(minHeight: widget.rowHeight),
                color: background,
                padding: _rowPadding,
                child: Row(
                  children: [
                    ..._cells(
                      [for (final c in widget.columns) c.cellBuilder(widget.item)],
                      widget.widths,
                      [for (final c in widget.columns) c.alignment],
                    ),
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
                  color: selected ? AppColors.accent : Colors.transparent,
                ),
              ),
              // Focus clavier : contour accent, pour le distinguer du survol.
              if (_focused)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: AppColors.accent))),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    // Lecteur d'écran : une ligne, annoncée comme bouton si elle est cliquable, et sélectionnée.
    return Semantics(container: true, button: onTap != null, selected: selected, child: row);
  }
}

// ─────────────────────────────────────────────
//  ERROR STATE
// ─────────────────────────────────────────────

class _AppTableErrorState extends StatelessWidget {
  const _AppTableErrorState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 32, color: AppColors.danger),
          const SizedBox(height: AppSpacing.md),
          Text(message, style: AppTextStyles.body, textAlign: TextAlign.center),
          if (retry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: retry, child: const Text(AppTexts.retry)),
          ],
        ],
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
