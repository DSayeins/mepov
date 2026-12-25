import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mepov/features/cashier/presentation/bloc/closure_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/closure_screen.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mocktail/mocktail.dart';

class _MockClosureBloc extends MockBloc<ClosureEvent, ClosureState> implements ClosureBloc {}

class _MockClosureGuard extends Mock implements ClosureGuard {}

void main() {
  late _MockClosureBloc bloc;
  late _MockClosureGuard closureGuard;

  // Espèces attendues : 10 000 encaissés en espèces − 2 000 de dépense en espèces = 8 000.
  final register = CurrentRegister(
    start: DateTime(2026, 11, 1, 8, 30),
    entry: CashierEntry(
      id: 'current',
      createdAt: DateTime(2026, 11, 2),
      paymentsByMethod: const {PaymentMethod.cash: 10000, PaymentMethod.wave: 3000},
      expense: 2000,
      cashExpense: 2000,
    ),
  );
  final emptyRegister = CurrentRegister(
    start: DateTime(2026, 11, 1, 8, 30),
    entry: CashierEntry(id: 'current', createdAt: DateTime(2026, 11, 2)),
  );
  final closure = CashierClosure(
    id: 'c1',
    number: 7,
    shopId: 's1',
    shopName: 'Boutique',
    periodStart: DateTime(2026, 11, 1, 8, 30),
    periodEnd: DateTime(2026, 11, 2, 19),
    paymentsByMethod: const {PaymentMethod.cash: 10000},
    expense: 2000,
    refund: 0,
    cashExpense: 2000,
    cashRefund: 0,
    salesCount: 1,
    expensesCount: 1,
    expected: 8000,
    counted: 8000,
    gap: 0,
    userId: 'u1',
    userName: 'Awa',
    createdAt: DateTime(2026, 11, 2, 19),
  );

  setUpAll(() => registerFallbackValue(const ClosureLoadRequested()));

  setUp(() {
    bloc = _MockClosureBloc();
    closureGuard = _MockClosureGuard();
    when(() => closureGuard.refresh()).thenAnswer((_) async {});
    when(() => closureGuard.pending).thenReturn(false);
    sl.registerSingleton<ClosureGuard>(closureGuard);
  });

  tearDown(() => sl.reset());

  Future<void> pumpView(WidgetTester tester, ClosureState initial, [List<ClosureState> next = const []]) async {
    tester.view.physicalSize = const Size(1366, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    whenListen(bloc, Stream.fromIterable(next), initialState: initial);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<ClosureBloc>.value(value: bloc, child: const ClosureView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder countedField() => find.byKey(const Key('closure-counted'));

  /// Saisit [amount] et valide le comptage.
  Future<void> count(WidgetTester tester, String amount) async {
    await tester.enterText(countedField(), amount);
    await tester.pump();
    await tester.tap(find.text(AppTexts.closureCountSubmit));
    await tester.pumpAndSettle();
  }

  testWidgets('clôture de la veille en attente : bandeau qui explique le blocage', (tester) async {
    when(() => closureGuard.pending).thenReturn(true);
    await pumpView(tester, ClosureReady(register));

    expect(find.text(AppTexts.closurePendingTitle), findsOneWidget);
    expect(find.text(AppTexts.closurePendingMessage), findsOneWidget);
  });

  testWidgets('pas de clôture en attente : pas de bandeau', (tester) async {
    await pumpView(tester, ClosureReady(register));
    expect(find.text(AppTexts.closurePendingTitle), findsNothing);
  });

  testWidgets('comptage à l\'aveugle : aucun montant ni écart avant sa validation, même en tapant', (tester) async {
    await pumpView(tester, ClosureReady(register));
    await tester.enterText(countedField(), '7500');
    await tester.pump();

    expect(find.text(AppTexts.closureSince('01/11/2026 08:30')), findsOneWidget);
    expect(find.text(AppTexts.closureBlind), findsOneWidget);
    for (final hidden in [AppTexts.closureExpected, AppTexts.closurePaymentsTotal, PaymentMethod.cash.label]) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
    // Attendu, encaissé en espèces, total, dépenses.
    for (final amount in ['8 000', '10 000', '13 000', '2 000']) {
      expect(find.text(amount), findsNothing, reason: amount);
    }
    expect(find.byKey(const Key('closure-gap')), findsNothing);
    expect(find.text(AppTexts.closureReason), findsNothing);
    expect(find.text(AppTexts.closureSubmit), findsNothing);
    verifyNever(() => bloc.add(any(that: isA<ClosureCounted>())));
  });

  testWidgets('comptage validé (Entrée) : encaissements par mode et espèces attendues affichés', (tester) async {
    await pumpView(tester, ClosureReady(register));
    await tester.enterText(countedField(), '7500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.closureBlind), findsNothing);
    expect(find.text(PaymentMethod.cash.label), findsOneWidget);
    expect(find.text(PaymentMethod.wave.label), findsOneWidget);
    expect(find.text(AppTexts.closureExpected), findsOneWidget);
    expect(find.text('8 000'), findsOneWidget);
    expect(find.text('7 500'), findsOneWidget);
    expect(find.text(AppTexts.closureSubmit), findsOneWidget);
  });

  testWidgets('écart en rouge, avec motif ; « Recompter » recache les montants', (tester) async {
    await pumpView(tester, ClosureReady(register));
    await count(tester, '7500');

    final gap = tester.widget<Text>(find.byKey(const Key('closure-gap')));
    expect(gap.data, '-500');
    expect(gap.style?.color, AppColors.danger);
    expect(find.text(AppTexts.closureReason), findsOneWidget);
    expect(find.text(AppTexts.closureComment), findsOneWidget);

    await tester.tap(find.text(AppTexts.closureRecount));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.closureExpected), findsNothing);
    expect(find.byKey(const Key('closure-gap')), findsNothing);
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect((field.controller.text, field.focusNode.hasPrimaryFocus), ('7 500', true));

    await count(tester, '8000');
    // Chaque affichage de l'écart est transmis au bloc, qui journalise.
    verifyInOrder([() => bloc.add(const ClosureCounted(7500)), () => bloc.add(const ClosureCounted(8000))]);
    expect(tester.widget<Text>(find.byKey(const Key('closure-gap'))).data, '0');
    expect(find.text(AppTexts.closureReason), findsNothing);
    expect(find.text(AppTexts.closureComment), findsNothing);
  });

  testWidgets('validation après confirmation : montant, motif et commentaire envoyés', (tester) async {
    await pumpView(tester, ClosureReady(register));

    await count(tester, '7500');
    await tester.tap(find.byKey(const Key('closure-reason')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ClosureReason.lossOrTheft.label).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('closure-comment')), '  billet perdu  ');

    await tester.tap(find.text(AppTexts.closureSubmit));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any(that: isA<ClosureSubmitted>())));

    expect(find.text(AppTexts.closureConfirmMessage), findsOneWidget);
    await tester.tap(find.text(AppTexts.confirm));
    await tester.pumpAndSettle();

    verify(
      () => bloc.add(const ClosureSubmitted(counted: 7500, reason: ClosureReason.lossOrTheft, comment: 'billet perdu')),
    ).called(1);
  });

  testWidgets('écart nul : ni motif ni commentaire envoyés', (tester) async {
    await pumpView(tester, ClosureReady(register));

    await count(tester, '8000');
    await tester.tap(find.text(AppTexts.closureSubmit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.confirm));
    await tester.pumpAndSettle();

    verify(() => bloc.add(const ClosureSubmitted(counted: 8000))).called(1);
  });

  testWidgets('sans montant compté, le comptage ne peut pas être validé', (tester) async {
    await pumpView(tester, ClosureReady(register));

    await tester.tap(find.text(AppTexts.closureCountSubmit));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.closureExpected), findsNothing);
    expect(countedField(), findsOneWidget);
  });

  testWidgets('caisse vide : message, pas de formulaire ni de bouton de validation', (tester) async {
    await pumpView(tester, ClosureReady(emptyRegister));

    expect(find.text(AppTexts.closureEmpty), findsOneWidget);
    expect(find.text(AppTexts.closureSubmit), findsNothing);
    expect(countedField(), findsNothing);
  });

  testWidgets('clôture validée : succès, impression du ticket Z et retour à la caisse suivante', (tester) async {
    await pumpView(tester, ClosureSubmitting(register), [ClosureDone(closure)]);

    expect(find.text(AppTexts.closureDone(7)), findsOneWidget);
    // Clôture validée : la garde est rafraîchie pour lever le blocage.
    verify(() => closureGuard.refresh()).called(1);

    await tester.tap(find.text(AppTexts.closurePrint));
    await tester.pump();
    verify(() => bloc.add(TicketZPrintRequested(closure))).called(1);

    await tester.tap(find.text(AppTexts.closureNext));
    await tester.pump();
    verify(() => bloc.add(const ClosureLoadRequested())).called(1);
  });

  testWidgets('échec d\'impression : message, la clôture reste affichée avec son bouton', (tester) async {
    await pumpView(tester, ClosureDone(closure), [const ClosureFailure('imprimante absente')]);

    expect(find.text('imprimante absente'), findsOneWidget);
    expect(find.text(AppTexts.closureDone(7)), findsOneWidget);
    expect(find.text(AppTexts.closurePrint), findsOneWidget);
    verifyNever(() => bloc.add(const ClosureLoadRequested()));
  });

  testWidgets('échec de validation : message et rechargement de la caisse', (tester) async {
    await pumpView(tester, ClosureReady(register), [ClosureSubmitting(register), const ClosureFailure('disque plein')]);

    expect(find.text('disque plein'), findsOneWidget);
    verify(() => bloc.add(const ClosureLoadRequested())).called(1);
  });

  testWidgets('échec de chargement : message et « Réessayer »', (tester) async {
    await pumpView(tester, const ClosureLoading(), [const ClosureFailure('base illisible')]);

    expect(find.text('base illisible'), findsWidgets);
    verifyNever(() => bloc.add(const ClosureLoadRequested()));

    await tester.tap(find.text(AppTexts.retry));
    await tester.pump();
    verify(() => bloc.add(const ClosureLoadRequested())).called(1);
  });

  testWidgets('ClosureScreen fournit le bloc et charge la caisse en cours', (tester) async {
    whenListen(bloc, const Stream<ClosureState>.empty(), initialState: const ClosureLoading());
    sl.registerFactory<ClosureBloc>(() => bloc);
    addTearDown(sl.reset);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ClosureScreen())));

    verify(() => bloc.add(const ClosureLoadRequested())).called(1);
  });
}
