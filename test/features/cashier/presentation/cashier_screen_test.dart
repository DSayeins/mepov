import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_detail_panel.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_screen.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_summary_bar.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetCashier extends Mock implements GetCashier {}

class _MockExportCashier extends Mock implements ExportCashier {}

void main() {
  late _MockGetCashier getCashier;
  late UserService userService;

  final day = CashierEntry(
    id: '2026-09-30',
    createdAt: DateTime(2026, 9, 30),
    paymentsByMethod: const {PaymentMethod.cash: 10000},
    expense: 2000,
    cashExpense: 2000,
  );
  const dayLabel = 'Mercredi 30 septembre 2026';

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    getCashier = _MockGetCashier();
    userService = UserService()..set('Admin', UserRole.admin);
    sl.registerSingleton<UserService>(userService);
    sl.registerFactory<CashierBloc>(() => CashierBloc(getCashier: getCashier, exportCashier: _MockExportCashier()));
  });

  tearDown(() => sl.reset());

  void answer(Either<Failure, List<CashierEntry>> result) =>
      when(() => getCashier(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) async => result);

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CashierScreen())));
    await tester.pumpAndSettle();
  }

  testWidgets('non-admin : accès refusé, rien n\'est chargé', (tester) async {
    userService.set('Caissier', UserRole.cashier);
    await pumpScreen(tester);

    expect(find.text(AppTexts.errorUnauthorized), findsOneWidget);
    verifyNever(() => getCashier(from: any(named: 'from'), to: any(named: 'to')));
  });

  testWidgets('premier chargement sur le mois en cours, récapitulatif et carte du jour', (tester) async {
    answer(Right([day]));
    await pumpScreen(tester);

    final (from, to) = DatePreset.thisMonth.range();
    verify(() => getCashier(from: from, to: to)).called(1);
    expect(find.byType(CashierSummaryBar), findsOneWidget);
    expect(find.text(dayLabel), findsOneWidget);
  });

  testWidgets('échec : message et « Réessayer » qui relance le chargement', (tester) async {
    answer(const Left(DatabaseFailure()));
    await pumpScreen(tester);

    expect(find.text(const DatabaseFailure().message), findsOneWidget);
    // Le message n'apparaît qu'une fois : pas de snackbar en plus (point 15).
    expect(find.byType(SnackBar), findsNothing);

    answer(Right([day]));
    await tester.tap(find.text(AppTexts.retry));
    await tester.pumpAndSettle();

    expect(find.text(dayLabel), findsOneWidget);
  });

  testWidgets('période vide : rappel du filtre, l\'effacer charge tout l\'historique', (tester) async {
    answer(const Right([]));
    await pumpScreen(tester);

    expect(find.text('${AppTexts.cashierEmptyFiltered} : ${DatePreset.thisMonth.label}'), findsOneWidget);

    await tester.tap(find.text(AppTexts.cashierClearFilter));
    await tester.pumpAndSettle();

    verify(() => getCashier(from: null, to: null)).called(1);
  });

  testWidgets('rafraîchissement : la liste reste affichée sous une barre de progression', (tester) async {
    answer(Right([day]));
    await pumpScreen(tester);

    final pending = Completer<Either<Failure, List<CashierEntry>>>();
    when(() => getCashier(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) => pending.future);
    await tester.tap(find.text(DatePreset.thisYear.label));
    await tester.pump();

    expect(find.text(dayLabel), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    pending.complete(Right([day]));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  // Sans la barre latérale de l'AppShell : la largeur réelle (618 px) est testée dans cashier_card_test.
  testWidgets('clic sur une journée : panneau de détail, sans débordement', (tester) async {
    answer(Right([day]));
    await pumpScreen(tester);

    await tester.tap(find.text(dayLabel));
    await tester.pumpAndSettle();

    expect(find.byType(CashierDetailPanel), findsOneWidget);
  });
}
