import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_detail_panel.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_screen.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/presentation/views/credit_screen.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_detail_panel.dart';
import 'package:mepov/features/sale/presentation/views/sale_history_view.dart';

class _MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

class _MockCreditBloc extends MockBloc<CreditEvent, CreditState> implements CreditBloc {}

class _MockCashierBloc extends MockBloc<CashierEvent, CashierState> implements CashierBloc {}

/// Plus petite fenêtre (1366 × 720), menu déplié, détail ouvert : rien ne déborde (un débordement fait
/// échouer le test), avec les vraies polices et de gros montants.
void main() {
  final client = Client(id: 'c1', name: 'Établissements Awa Diop & Fils', phone: '77 123 45 67', createdAt: DateTime(2026));

  Sale saleOf(String id, {Client? client}) => Sale(
    id: id,
    type: SaleType.credit,
    status: SaleStatus.deferred,
    total: 12500000,
    createdAt: DateTime(2026, 11, 12, 18, 45),
    userName: 'Mamadou Traoré',
    client: client,
    items: [
      for (var i = 0; i < 12; i++)
        SaleItem(
          id: '$id-$i',
          saleId: id,
          productId: 'p$i',
          productName: 'Riz parfumé longue conservation 25 kg',
          quantity: 120,
          unitPrice: 1250000,
          reduction: 50000,
        ),
    ],
  );

  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    Future<ByteData> font(String name) async => ByteData.sublistView(await File('assets/fonts/$name.ttf').readAsBytes());
    final sora = FontLoader('Sora');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      sora.addFont(font('Sora-$weight'));
    }
    final mono = FontLoader('JetBrainsMono')
      ..addFont(font('JetBrainsMono-Regular'))
      ..addFont(font('JetBrainsMono-Medium'));
    await Future.wait([sora.load(), mono.load()]);
  });

  tearDown(() => sl.reset());

  /// Zone de contenu laissée par le menu et la barre du haut (52 px).
  Future<void> pumpContent(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1366 - AppSidebar.width, 720 - 52);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: Scaffold(body: screen)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('historique des ventes', (tester) async {
    final bloc = _MockSaleBloc();
    whenListen(bloc, Stream<SaleState>.value(SaleLoaded([for (var i = 0; i < 9; i++) saleOf('s$i', client: client)])), initialState: SaleInitial());
    await pumpContent(tester, BlocProvider<SaleBloc>.value(value: bloc, child: const SaleHistoryView()));
    await tester.tap(find.text(client.name).first);
    await tester.pumpAndSettle();
    expect(find.byType(SaleDetailPanel), findsOneWidget);
  });

  testWidgets('crédits', (tester) async {
    final bloc = _MockCreditBloc();
    final debtor = Client(id: 'c1', name: client.name, phone: client.phone, createdAt: DateTime(2026), sales: [for (var i = 0; i < 4; i++) saleOf('s$i')]);
    whenListen(bloc, Stream<CreditState>.value(CreditLoaded([debtor])), initialState: CreditInitial());
    sl.registerFactory<CreditBloc>(() => bloc);
    await pumpContent(tester, const CreditScreen());
    await tester.tap(find.text(client.name));
    await tester.pumpAndSettle();
    expect(find.text(client.name), findsNWidgets(2));
  });

  testWidgets('historique de caisse', (tester) async {
    final bloc = _MockCashierBloc();
    final day = CashierEntry(
      id: '2026-09-30',
      createdAt: DateTime(2026, 9, 30),
      paymentsByMethod: {for (final m in PaymentMethod.values) m: 12500000},
      expense: 2000000,
      cashExpense: 2000000,
      saleItems: [for (var i = 0; i < 6; i++) saleOf('s$i', client: client)],
    );
    whenListen(bloc, Stream<CashierState>.value(CashierLoaded(CashierHistory(legacyDays: [day]))), initialState: CashierInitial());
    sl
      ..registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin))
      ..registerFactory<CashierBloc>(() => bloc);
    await pumpContent(tester, const CashierScreen());
    await tester.tap(find.text('Mercredi 30 septembre 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(CashierDetailPanel), findsOneWidget);
  });
}
