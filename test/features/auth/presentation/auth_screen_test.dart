import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/auth/presentation/views/auth_screen.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late _MockAuthBloc bloc;
  late StreamController<AuthState> states;

  setUp(() {
    bloc = _MockAuthBloc();
    states = StreamController<AuthState>();
    whenListen(bloc, states.stream, initialState: AuthInitial());
  });

  tearDown(() => states.close());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: BlocProvider<AuthBloc>.value(value: bloc, child: const AuthScreen())),
    );
    await tester.pumpAndSettle();
  }

  EditableText field(WidgetTester tester, int index) =>
      tester.widget<EditableText>(find.byType(EditableText).at(index));

  testWidgets("à l'ouverture, le curseur est dans l'identifiant", (tester) async {
    await pumpScreen(tester);
    expect(field(tester, 0).focusNode.hasFocus, isTrue);
  });

  testWidgets("Entrée dans l'identifiant passe au mot de passe", (tester) async {
    await pumpScreen(tester);
    await tester.enterText(find.byType(EditableText).first, 'awa');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(field(tester, 1).focusNode.hasFocus, isTrue);
  });

  testWidgets('échec : message affiché avec le style commun (icône et couleur d\'erreur)', (tester) async {
    await pumpScreen(tester);
    states.add(const AuthFailure('Identifiants incorrects'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Identifiants incorrects'), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.error_outline_rounded));
    expect(icon.color, AppColors.danger);
    expect(find.text(AppTexts.authLoginButton), findsOneWidget);
  });

  testWidgets("Tab depuis l'identifiant passe aussi au mot de passe", (tester) async {
    await pumpScreen(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(field(tester, 1).focusNode.hasFocus, isTrue);
  });
}
