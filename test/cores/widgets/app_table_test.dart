import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
