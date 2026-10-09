import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_empty_state.dart';

void main() {
  Future<void> pump(WidgetTester tester, DateFilter filter, VoidCallback onClear) =>
      tester.pumpWidget(MaterialApp(home: CashierEmptyState(filter: filter, onClearFilter: onClear)));

  testWidgets('sans filtre : pas de bouton pour effacer', (tester) async {
    await pump(tester, const DateFilter.none(), () {});
    expect(find.text(AppTexts.cashierEmptySubtitle), findsOneWidget);
    expect(find.text(AppTexts.cashierClearFilter), findsNothing);
  });

  testWidgets('avec un filtre : le rappelle et permet de l\'effacer', (tester) async {
    var cleared = false;
    await pump(tester, const DateFilter.preset(DatePreset.thisMonth), () => cleared = true);

    expect(find.text('${AppTexts.cashierEmptyFiltered} : ${DatePreset.thisMonth.label}'), findsOneWidget);
    await tester.tap(find.text(AppTexts.cashierClearFilter));
    expect(cleared, isTrue);
  });
}
