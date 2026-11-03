import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/widgets/app_list_tile.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget tile) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 300, child: tile)))));

  BoxDecoration decoration(WidgetTester tester) =>
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;

  testWidgets('ligne : le fond s\'éclaircit au survol', (tester) async {
    await pump(tester, const AppListTile(child: Text('Riz')));
    expect(decoration(tester).color, AppColors.bgSurface);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Riz')));
    await tester.pumpAndSettle();
    expect(decoration(tester).color, AppColors.bgElevated);
  });

  testWidgets('carte bordée : la bordure se renforce au survol', (tester) async {
    await pump(tester, const AppListTile(bordered: true, child: Text('Awa')));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Awa')));
    await tester.pumpAndSettle();
    expect((decoration(tester).border! as Border).top.color, AppColors.borderStrong);
  });

  testWidgets('avec onTap : clic, et au clavier Tab puis Entrée ; contour accent au focus', (tester) async {
    var taps = 0;
    await pump(tester, AppListTile(onTap: () => taps++, child: const Text('Riz')));

    await tester.tap(find.text('Riz'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect((decoration(tester).border! as Border).top.color, AppColors.accent);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 2);
  });

  testWidgets('builder : mis en évidence quand un bouton de la ligne a le focus (Tab)', (tester) async {
    await pump(
      tester,
      AppListTile.builder(
        builder: (context, highlighted) => Row(
          children: [
            Text(highlighted ? 'visibles' : 'cachées'),
            IconButton(onPressed: () {}, icon: const Icon(Icons.edit_outlined)),
          ],
        ),
      ),
    );
    expect(find.text('cachées'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('visibles'), findsOneWidget);
  });

  testWidgets('lecteur d\'écran : bouton seulement si la ligne est cliquable', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, AppListTile(onTap: () {}, child: const Text('Riz')));
    expect(tester.getSemantics(find.text('Riz')), containsSemantics(isButton: true));

    await pump(tester, const AppListTile(child: Text('Sel')));
    expect(tester.getSemantics(find.text('Sel')), containsSemantics(isButton: false));
    semantics.dispose();
  });

  testWidgets('sans onTap : pas de focus clavier', (tester) async {
    await pump(tester, const AppListTile(child: Text('Riz')));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect((decoration(tester).border! as Border).top.color, Colors.transparent);
  });
}
