import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_detail_panel.dart';
import 'package:mepov/features/sale/presentation/views/sale_history_view.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  setUpAll(() => registerFallbackValue(const LoadSalesRequested()));

  final sale = Sale(
    id: 's1',
    type: SaleType.credit,
    status: SaleStatus.deferred,
    total: 12500,
    createdAt: DateTime(2026, 11, 2),
    client: Client(id: 'c1', name: 'Awa Diop', phone: '77 123 45 67', createdAt: DateTime(2026)),
    items: const [
      SaleItem(id: 'i1', saleId: 's1', productId: 'p1', productName: 'Riz parfumé', quantity: 1, unitPrice: 12500),
    ],
  );

  test('recherche vide : tout correspond', () => expect(matchesSaleQuery(sale, '  '), isTrue));

  test('recherche par client (nom ou téléphone)', () {
    expect(matchesSaleQuery(sale, 'awa'), isTrue);
    expect(matchesSaleQuery(sale, '77 123'), isTrue);
  });

  test("recherche par article", () => expect(matchesSaleQuery(sale, 'RIZ'), isTrue));

  test('recherche par montant, espaces ignorés', () {
    expect(matchesSaleQuery(sale, '12 500'), isTrue);
    expect(matchesSaleQuery(sale, '9000'), isFalse);
  });

  test('aucune correspondance', () => expect(matchesSaleQuery(sale, 'huile'), isFalse));

  testWidgets('un clic sur une vente ouvre son détail', (tester) async {
    await initializeDateFormatting('fr_FR');
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _MockSaleBloc();
    whenListen(bloc, Stream<SaleState>.fromIterable([SaleLoaded([sale])]), initialState: SaleInitial());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BlocProvider<SaleBloc>.value(value: bloc, child: const SaleHistoryView())),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Awa Diop'));
    await tester.pump();

    expect(find.byType(SaleDetailPanel), findsOneWidget);
  });

  testWidgets('échec du chargement : message et « Réessayer » qui recharge', (tester) async {
    await initializeDateFormatting('fr_FR');
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _MockSaleBloc();
    whenListen(bloc, Stream<SaleState>.fromIterable([const SaleFailure('Base indisponible')]), initialState: SaleInitial());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BlocProvider<SaleBloc>.value(value: bloc, child: const SaleHistoryView())),
      ),
    );
    await tester.pump();
    expect(find.text('Base indisponible'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    clearInteractions(bloc);
    await tester.tap(find.text(AppTexts.retry));
    verify(() => bloc.add(any(that: isA<LoadSalesRequested>()))).called(1);
  });
}

class _MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}
