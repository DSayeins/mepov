import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/print_ticket_z.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_detail_panel.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_screen.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_summary_bar.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetCashier extends Mock implements GetCashier {}

class _MockExportCashier extends Mock implements ExportCashier {}

class _MockPrintTicketZ extends Mock implements PrintTicketZ {}

CashierClosure _closure(int number, DateTime start, DateTime end, {int gap = 0}) => CashierClosure(
  id: 'z$number',
  number: number,
  shopId: 's1',
  shopName: 'Boutique',
  periodStart: start,
  periodEnd: end,
  paymentsByMethod: const {},
  expense: 0,
  refund: 0,
  cashExpense: 0,
  cashRefund: 0,
  salesCount: 0,
  expensesCount: 0,
  expected: 0,
  counted: gap,
  gap: gap,
  userId: '1',
  userName: 'Awa',
  createdAt: end,
);

void main() {
  late _MockGetCashier getCashier;
  late _MockPrintTicketZ printTicketZ;
  late UserService userService;

  final day = CashierEntry(
    id: '2026-09-30',
    createdAt: DateTime(2026, 9, 30),
    paymentsByMethod: const {PaymentMethod.cash: 10000},
    expense: 2000,
    cashExpense: 2000,
  );
  const dayLabel = 'Mercredi 30 septembre 2026';
  final dayHistory = CashierHistory(legacyDays: [day]);

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    getCashier = _MockGetCashier();
    printTicketZ = _MockPrintTicketZ();
    userService = UserService()..set('Admin', UserRole.admin);
    sl.registerSingleton<UserService>(userService);
    sl.registerFactory<CashierBloc>(
      () => CashierBloc(getCashier: getCashier, exportCashier: _MockExportCashier(), printTicketZ: printTicketZ),
    );
  });

  tearDown(() => sl.reset());

  void answer(Either<Failure, CashierHistory> result) =>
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
    answer(Right(dayHistory));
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

    answer(Right(dayHistory));
    await tester.tap(find.text(AppTexts.retry));
    await tester.pumpAndSettle();

    expect(find.text(dayLabel), findsOneWidget);
  });

  testWidgets('période vide : rappel du filtre, l\'effacer charge tout l\'historique', (tester) async {
    answer(const Right(CashierHistory()));
    await pumpScreen(tester);

    expect(find.text('${AppTexts.cashierEmptyFiltered} : ${DatePreset.thisMonth.label}'), findsOneWidget);

    await tester.tap(find.text(AppTexts.cashierClearFilter));
    await tester.pumpAndSettle();

    verify(() => getCashier(from: null, to: null)).called(1);
  });

  testWidgets('rafraîchissement : la liste reste affichée sous une barre de progression', (tester) async {
    answer(Right(dayHistory));
    await pumpScreen(tester);

    final pending = Completer<Either<Failure, CashierHistory>>();
    when(() => getCashier(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) => pending.future);
    await tester.tap(find.text(DatePreset.thisYear.label));
    await tester.pump();

    expect(find.text(dayLabel), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    pending.complete(Right(dayHistory));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  // Sans la barre latérale de l'AppShell : la largeur réelle (618 px) est testée dans cashier_card_test.
  testWidgets('clic sur une journée : panneau de détail, sans débordement', (tester) async {
    answer(Right(dayHistory));
    await pumpScreen(tester);

    await tester.tap(find.text(dayLabel));
    await tester.pumpAndSettle();

    expect(find.byType(CashierDetailPanel), findsOneWidget);
  });

  group('historique caisse par caisse', () {
    final z1 = _closure(1, DateTime(2026, 10, 30, 8), DateTime(2026, 10, 31, 20), gap: -1500);
    final z2 = _closure(2, DateTime(2026, 10, 31, 20), DateTime(2026, 11, 1, 20));
    final currentStart = DateTime(2026, 11, 1, 20);
    final history = CashierHistory(
      current: CashRegister(entry: CashierEntry(id: currentStart.toIso8601String(), createdAt: currentStart)),
      closed: [
        CashRegister(entry: CashierEntry(id: z2.periodStart.toIso8601String(), createdAt: z2.periodStart), closure: z2),
        CashRegister(entry: CashierEntry(id: z1.periodStart.toIso8601String(), createdAt: z1.periodStart), closure: z1),
      ],
      legacyDays: [day],
    );
    final currentLabel = AppTexts.closureSince(Convert.dateTimeToDisplay(currentStart));

    setUpAll(() => registerFallbackValue(z1));

    testWidgets('sections dans l\'ordre : en cours, clôturées, avant la mise en service', (tester) async {
      answer(Right(history));
      await pumpScreen(tester);

      final labels = [
        currentLabel,
        AppTexts.ticketZName(2),
        AppTexts.ticketZName(1),
        AppTexts.cashierHistoryLegacy,
        dayLabel,
      ];
      for (final label in labels) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      final tops = [for (final label in labels) tester.getTopLeft(find.text(label)).dy];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]), reason: labels[i]);
      }
      expect(find.text(AppTexts.cashierHistoryOpen), findsOneWidget);
    });

    testWidgets('badges « Juste » et « Écart »', (tester) async {
      answer(Right(history));
      await pumpScreen(tester);

      expect(find.text(AppTexts.cashierHistoryJust), findsOneWidget);
      expect(find.text(AppTexts.cashierHistoryGap(Convert.signedNumberToDisplay(-1500))), findsOneWidget);
    });

    testWidgets('détail d\'une caisse clôturée : instantané et réimpression du ticket Z', (tester) async {
      answer(Right(history));
      when(() => printTicketZ(any())).thenAnswer((_) async => const Right(unit));
      await pumpScreen(tester);

      await tester.tap(find.text(AppTexts.ticketZName(1)));
      await tester.pumpAndSettle();

      expect(find.byType(CashierDetailPanel), findsOneWidget);
      await tester.tap(find.text(AppTexts.closurePrint));
      await tester.pumpAndSettle();

      verify(() => printTicketZ(z1)).called(1);
    });

    testWidgets('échec de réimpression : snackbar d\'erreur', (tester) async {
      answer(Right(history));
      when(() => printTicketZ(any())).thenAnswer((_) async => const Left(UnknownFailure(message: 'ko')));
      await pumpScreen(tester);

      await tester.tap(find.text(AppTexts.ticketZName(1)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppTexts.closurePrint));
      await tester.pump();

      expect(find.text('ko'), findsOneWidget);
    });

    testWidgets('pas de réimpression sur une journée d\'avant la mise en service', (tester) async {
      answer(Right(history));
      await pumpScreen(tester);

      await tester.tap(find.text(dayLabel));
      await tester.pumpAndSettle();

      expect(find.byType(CashierDetailPanel), findsOneWidget);
      expect(find.text(AppTexts.closurePrint), findsNothing);
    });
  });
}
