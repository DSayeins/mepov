import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/widgets/app_stats_panel.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<String> items) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox(
          height: 300,
          child: AppStatsPanel<String>(
            title: 'Plus vendus',
            icon: Icons.trending_up_rounded,
            color: Colors.green,
            items: items,
            emptyMessage: 'Aucune vente sur la période',
            itemBuilder: Text.new,
          ),
        ),
      ),
    ),
  );

  testWidgets('liste vide : le message remplace la liste', (tester) async {
    await pump(tester, []);
    expect(find.text('Aucune vente sur la période'), findsOneWidget);
  });

  testWidgets('liste non vide : les éléments, sans le message', (tester) async {
    await pump(tester, ['Riz 5 kg']);
    expect(find.text('Riz 5 kg'), findsOneWidget);
    expect(find.text('Aucune vente sur la période'), findsNothing);
  });
}
