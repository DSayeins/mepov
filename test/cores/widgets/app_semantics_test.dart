import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_filter_chip.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/cores/widgets/app_stat_card.dart';
import 'package:mepov/cores/widgets/app_tab_button.dart';
import 'package:mepov/cores/widgets/app_table.dart';

/// Ce qu'un lecteur d'écran lit des composants communs : un nom, un rôle et un état par élément.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: child))));

  testWidgets('boutons à icône seule : nom et action sur le même élément', (tester) async {
    await pump(
      tester,
      Row(
        children: [
          AppRefreshButton(onTap: () {}),
          AppTableAction(icon: Icons.close, hoverColor: AppColors.danger, tooltip: AppTexts.close, onTap: () {}),
        ],
      ),
    );
    for (final name in [AppTexts.refresh, AppTexts.close]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(label: name, isButton: true, hasTapAction: true),
      );
    }
  });

  testWidgets('puce de filtre : cochée ou non ; la croix a son propre nom', (tester) async {
    await pump(
      tester,
      Column(
        children: [
          AppFilterChip(label: 'Hier', active: true, onTap: () {}),
          AppFilterChip(label: 'Du 1 au 3', active: false, onTap: () {}, onClear: () {}),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Hier')),
      isSemantics(hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Du 1 au 3')),
      isSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(AppTexts.dateRangeClear)),
      isSemantics(isButton: true, hasTapAction: true),
    );
  });

  testWidgets('onglet : choix exclusif, coché si affiché', (tester) async {
    await pump(tester, AppTabButton(label: 'Reçus', icon: Icons.inbox, active: true, onTap: () {}));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Reçus')),
      isSemantics(isInMutuallyExclusiveGroup: true, hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
  });

  testWidgets('carte : libellé et valeur lus ensemble ; bouton si elle est cliquable', (tester) async {
    Widget card(VoidCallback? onTap) =>
        AppStatCard(label: 'Ventes', value: '12', icon: Icons.sell, color: AppColors.accent, onTap: onTap);
    await pump(tester, card(null));
    expect(tester.getSemantics(find.text('12')), isSemantics(label: 'VENTES\n12', isButton: false));
    await pump(tester, card(() {}));
    expect(tester.getSemantics(find.text('12')), isSemantics(label: 'VENTES\n12', isButton: true, hasTapAction: true));
  });

  testWidgets('champs : le libellé affiché à côté est le nom du champ, même rempli', (tester) async {
    await pump(
      tester,
      Column(
        children: [
          AppFormField(controller: TextEditingController(text: 'Awa'), label: 'Nom du client', hint: 'Ex. : Awa'),
          AppSearchField(onChanged: (_) {}),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.byType(EditableText).first),
      isSemantics(label: 'Nom du client', value: 'Awa', isTextField: true),
    );
    // Vide : l'indication seule, sans la répéter ; rempli : elle reste le nom du champ.
    final search = find.byType(EditableText).last;
    expect(tester.getSemantics(search), isSemantics(label: AppTexts.search, isTextField: true));
    await tester.enterText(search, 'riz');
    await tester.pumpAndSettle();
    expect(tester.getSemantics(search), isSemantics(label: AppTexts.search, value: 'riz', isTextField: true));
  });

  testWidgets('échec de chargement : annoncé dès son apparition', (tester) async {
    await pump(tester, const AppErrorState(message: 'Base indisponible'));
    expect(tester.getSemantics(find.text('Base indisponible')), isSemantics(isLiveRegion: true));
  });
}
