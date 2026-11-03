import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/widgets/app_table.dart';

void main() {
  group('resolveColumnWidths', () {
    test('fixes, puis flexibles selon leur poids', () {
      final widths = resolveColumnWidths(
        const [AppColumnWidth.fixed(100), AppColumnWidth.flex(1), AppColumnWidth.flex(3)],
        500,
        const {},
      );
      expect(widths, [100, 100, 300]);
    });

    test('intrinsèque bornée par min et max', () {
      const columns = [
        AppColumnWidth.intrinsic(min: 60, max: 120),
        AppColumnWidth.intrinsic(min: 60, max: 120),
        AppColumnWidth.flex(),
      ];
      expect(resolveColumnWidths(columns, 400, const {0: 20, 1: 300}), [60, 120, 220]);
    });

    test('écran trop étroit : seules les flexibles rétrécissent, jusqu\'à 0', () {
      final widths = resolveColumnWidths(
        const [AppColumnWidth.fixed(200), AppColumnWidth.intrinsic(), AppColumnWidth.flex()],
        250,
        const {1: 100},
      );
      expect(widths, [200, 100, 0]);
    });

    test('flex: reste un raccourci de AppColumnWidth.flex', () {
      final column = AppTableColumn<String>(label: 'Nom', flex: 4, cellBuilder: Text.new);
      expect((column.width as AppFlexColumnWidth).flex, 4);
    });
  });

  group('AppTable', () {
    Future<void> pump(WidgetTester tester, List<AppTableColumn<String>> columns, List<String> items) async {
      tester.view.physicalSize = const Size(1000, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(width: 800, height: 400, child: AppTable<String>(columns: columns, items: items)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Widget cell(String text) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);

    testWidgets('colonne intrinsèque : largeur du contenu le plus large, en-tête et lignes alignés', (tester) async {
      await pump(
        tester,
        [
          AppTableColumn(label: 'Code', width: const AppColumnWidth.intrinsic(), cellBuilder: (s) => cell('code-$s')),
          AppTableColumn(label: 'Nom', width: const AppColumnWidth.flex(), cellBuilder: (s) => cell('nom-$s')),
        ],
        ['a', 'beaucoup-plus-long'],
      );

      // Largeur naturelle du texte le plus long (sans contrainte), et non celle de sa cellule.
      final widest = tester
          .renderObject<RenderBox>(find.text('code-beaucoup-plus-long'))
          .getMaxIntrinsicWidth(double.infinity);
      expect(widest, greaterThan(tester.renderObject<RenderBox>(find.text('code-a')).getMaxIntrinsicWidth(double.infinity)));
      final nameHeader = tester.getTopLeft(find.text('NOM').last).dx;
      final nameRow = tester.getTopLeft(find.text('nom-a')).dx;
      final codeRow = tester.getTopLeft(find.text('code-a').last).dx;
      // La colonne Nom commence juste après la colonne Code (largeur du plus long + espace de 8).
      expect(nameRow - codeRow, moreOrLessEquals(widest + 8, epsilon: 0.5));
      expect(nameHeader, nameRow);
    });

    testWidgets('colonne intrinsèque bornée : un contenu plus large que max ne l\'élargit pas', (tester) async {
      await pump(
        tester,
        [
          AppTableColumn(label: 'Code', width: const AppColumnWidth.intrinsic(max: 60), cellBuilder: (s) => cell(s)),
          AppTableColumn(label: 'Nom', width: const AppColumnWidth.flex(), cellBuilder: (s) => cell('nom-$s')),
        ],
        ['une-valeur-tres-tres-longue'],
      );

      final codeRow = tester.getTopLeft(find.text('une-valeur-tres-tres-longue').last).dx;
      expect(tester.getTopLeft(find.text('nom-une-valeur-tres-tres-longue')).dx - codeRow, 60 + 8);
    });

    testWidgets('rechargement : lignes gardées sous une barre de progression, défilement conservé', (tester) async {
      final items = [for (var i = 0; i < 40; i++) 'ligne-$i'];
      final columns = [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)];
      Future<void> show(List<String> rows, {required bool loading}) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(columns: columns, items: rows, isLoading: loading),
            ),
          ),
        ),
      );

      await show(items, loading: false);
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      final offset = tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
      expect(offset, greaterThan(0));

      // L'écran passe une liste vide pendant le chargement : la table garde les lignes précédentes.
      await show(const [], loading: true);
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels, offset);

      await show(items, loading: false);
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets("clavier : Tab sur la première ligne, Entrée l'active, flèche bas passe à la suivante", (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: const ['a', 'b', 'c'],
                onRowTap: tapped.add,
              ),
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(tapped, ['a', 'b']);
    });

    testWidgets('ligne non cliquable : pas de focus clavier', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: const ['a'],
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<FocusableActionDetector>(), isNull);
    });

    testWidgets('échec sans lignes précédentes : message et « Réessayer »', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: const [],
                error: 'Base indisponible',
                onRetry: () => retries++,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Base indisponible'), findsOneWidget);
      expect(find.text(AppTexts.noData), findsNothing);
      await tester.tap(find.text(AppTexts.retry));
      expect(retries, 1);
    });

    testWidgets('échec après un chargement réussi : les lignes restent', (tester) async {
      Future<void> show(List<String> rows, {String? error}) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: rows,
                error: error,
              ),
            ),
          ),
        ),
      );
      await show(const ['a']);
      await show(const [], error: 'Création refusée');
      expect(find.text('a'), findsOneWidget);
      expect(find.text('Création refusée'), findsNothing);
    });

    testWidgets('sélection : reconnue par identifiant, fond distinct de celui des autres lignes', (tester) async {
      Color? rowColor(String text) {
        final container = tester.widget<AnimatedContainer>(
          find.ancestor(of: find.text(text), matching: find.byType(AnimatedContainer)).first,
        );
        return (container.decoration as BoxDecoration?)?.color;
      }

      // L'élément sélectionné a changé (nouvelle instance, libellé différent) : même identifiant « 1 ».
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<(String, String)>(
                columns: [AppTableColumn<(String, String)>(label: 'Nom', flex: 1, cellBuilder: (r) => cell(r.$2))],
                items: const [('1', 'vente 1 payée'), ('2', 'vente 2')],
                selectedItem: ('1', 'vente 1'),
                itemKey: (r) => r.$1,
              ),
            ),
          ),
        ),
      );

      expect(rowColor('vente 1 payée'), AppColors.accentSoft);
      expect(rowColor('vente 2'), AppColors.bgSurface);
    });

    testWidgets('premier chargement, sans lignes précédentes : spinner', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: const [],
                isLoading: true,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('colonne alignée à droite : cellules et en-tête au même bord droit', (tester) async {
      await pump(
        tester,
        [
          AppTableColumn(label: 'Nom', flex: 1, cellBuilder: (s) => cell('nom-$s')),
          AppTableColumn(
            label: 'Montant',
            width: const AppColumnWidth.fixed(120),
            alignment: Alignment.centerRight,
            cellBuilder: (s) => Text(s),
          ),
        ],
        ['5', '12 500'],
      );

      final right = tester.getTopRight(find.text('12 500')).dx;
      expect(tester.getTopRight(find.text('5')).dx, right);
      expect(tester.getTopRight(find.text('MONTANT')).dx, right);
      expect(tester.getTopLeft(find.text('5')).dx, greaterThan(tester.getTopLeft(find.text('12 500')).dx));
    });

    testWidgets("hauteur minimale : une ligne garde 50, une cellule sur plusieurs lignes l'agrandit", (tester) async {
      // Cellule empilée : chaque morceau (séparé par « | ») sur sa propre ligne.
      await pump(
        tester,
        [
          AppTableColumn(
            label: 'Nom',
            flex: 1,
            cellBuilder: (s) => Column(mainAxisSize: MainAxisSize.min, children: [for (final p in s.split('|')) Text(p)]),
          ),
        ],
        ['court', 'l1|l2|l3'],
      );

      double rowHeight(String text) => tester
          .getSize(find.ancestor(of: find.text(text), matching: find.byType(AnimatedContainer)).first)
          .height;
      expect(rowHeight('court'), 50);
      expect(rowHeight('l1'), greaterThan(50));
    });

    testWidgets('filtre sans résultat : « Aucun résultat » et bouton pour effacer, pas l\'état vide', (tester) async {
      var cleared = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: const [],
                emptyTitle: 'Aucun client',
                isFiltered: true,
                onClearFilters: () => cleared++,
              ),
            ),
          ),
        ),
      );

      expect(find.text(AppTexts.tableNoResults), findsOneWidget);
      expect(find.text('Aucun client'), findsNothing);
      await tester.tap(find.text(AppTexts.tableClearFilters));
      expect(cleared, 1);
    });

    testWidgets('tri : un clic sur l\'en-tête trie, un second inverse ; colonne sans clé non triable', (tester) async {
      await pump(
        tester,
        [
          AppTableColumn(label: 'Nom', flex: 1, cellBuilder: (s) => cell(s)),
          AppTableColumn(
            label: 'Montant',
            width: const AppColumnWidth.fixed(120),
            sortKey: (s) => int.parse(s.split('-').last),
            cellBuilder: (s) => cell('m-$s'),
          ),
        ],
        ['b-20', 'a-5', 'c-100'],
      );

      List<String> order() => [
        for (final s in ['b-20', 'a-5', 'c-100']) s,
      ]..sort((x, y) => tester.getTopLeft(find.text(x)).dy.compareTo(tester.getTopLeft(find.text(y)).dy));

      expect(order(), ['b-20', 'a-5', 'c-100']);
      await tester.tap(find.text('MONTANT'));
      await tester.pump();
      expect(order(), ['a-5', 'b-20', 'c-100']);
      await tester.tap(find.text('MONTANT'));
      await tester.pump();
      expect(order(), ['c-100', 'b-20', 'a-5']);

      // « Nom » n'a pas de clé de tri : un clic ne change rien.
      await tester.tap(find.text('NOM'));
      await tester.pump();
      expect(order(), ['c-100', 'b-20', 'a-5']);
    });

    testWidgets('compact : sans cadre ni ombre, en-tête de 36', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: AppTable<String>(
                compact: true,
                rowHeight: 40,
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, cellBuilder: cell)],
                items: const ['a'],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(ClipRRect), findsNothing);
      final header = find.ancestor(of: find.text('NOM'), matching: find.byType(Container)).first;
      expect(tester.getSize(header).height, 36);
      expect(tester.getSize(find.ancestor(of: find.text('a'), matching: find.byType(AnimatedContainer)).first).height, 40);
    });

    testWidgets('lecteur d\'écran : lignes cliquables en boutons, sélection et sens du tri annoncés', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: AppTable<String>(
                columns: [AppTableColumn<String>(label: 'Nom', flex: 1, sortKey: (s) => s, cellBuilder: cell)],
                items: const ['a', 'b'],
                selectedItem: 'a',
                onRowTap: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(tester.getSemantics(find.text('a')), containsSemantics(isButton: true, isSelected: true));
      expect(tester.getSemantics(find.text('b')), containsSemantics(isButton: true, isSelected: false));

      await tester.tap(find.text('NOM'));
      await tester.pump();
      expect(
        tester.getSemantics(find.text('NOM')),
        containsSemantics(isButton: true, value: AppTexts.tableSortedAscending),
      );
      semantics.dispose();
    });

    testWidgets('colonne fixe : largeur exacte, quelle que soit la largeur de la table', (tester) async {
      await pump(
        tester,
        [
          AppTableColumn(label: 'Statut', width: const AppColumnWidth.fixed(90), cellBuilder: (s) => cell(s)),
          AppTableColumn(label: 'Nom', flex: 1, cellBuilder: (s) => cell('nom-$s')),
        ],
        ['ok'],
      );

      expect(tester.getTopLeft(find.text('nom-ok')).dx - tester.getTopLeft(find.text('ok')).dx, 90 + 8);
    });
  });
}
