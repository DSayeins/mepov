import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/backup/presentation/views/backup_screen.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/views/product_screen.dart';
import 'package:mepov/features/promotion/domain/models/promotion.dart';
import 'package:mepov/features/promotion/presentation/bloc/promotion_bloc.dart';
import 'package:mepov/features/promotion/presentation/views/promotion_screen.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';
import 'package:mepov/features/server/presentation/views/server_screen.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_screen.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';
import 'package:mepov/features/user/presentation/views/user_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockPromotionBloc extends MockBloc<PromotionEvent, PromotionState> implements PromotionBloc {}

class _MockUserBloc extends MockBloc<UserEvent, UserState> implements UserBloc {}

class _MockServerBloc extends MockBloc<ServerEvent, ServerState> implements ServerBloc {}

class _MockBackupBloc extends MockBloc<BackupEvent, BackupState> implements BackupBloc {}

class _MockTransferBloc extends MockBloc<TransferEvent, TransferState> implements TransferBloc {}

class _MockDestinationBloc extends MockBloc<DestinationEvent, DestinationState> implements DestinationBloc {}

/// Échec de chargement : message et « Réessayer » à la place de la liste vide ; une liste déjà chargée
/// reste affichée quand une autre opération échoue.
void main() {
  setUp(() => sl.registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin)));
  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
    await tester.pump();
  }

  Future<void> retry(WidgetTester tester) async {
    expect(find.text('Panne'), findsOneWidget);
    await tester.tap(find.text(AppTexts.retry));
  }

  group('articles', () {
    late _MockProductBloc bloc;
    setUp(() => bloc = _MockProductBloc());
    Widget screen() => BlocProvider<ProductBloc>.value(value: bloc, child: const ProductScreen());

    testWidgets('échec : message et relance, pas « aucun article »', (tester) async {
      when(() => bloc.state).thenReturn(const ProductFailure('Panne'));
      await pump(tester, screen());
      expect(find.text(AppTexts.productEmptyTitle), findsNothing);
      clearInteractions(bloc);
      await retry(tester);
      verify(() => bloc.add(const LoadProductsRequested())).called(1);
    });

    testWidgets('liste chargée puis échec : la liste reste', (tester) async {
      final states = StreamController<ProductState>();
      addTearDown(states.close);
      final rice = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 9, createdAt: DateTime(2026, 10));
      whenListen(bloc, states.stream, initialState: ProductLoaded([rice]));
      await pump(tester, screen());
      states.add(const ProductFailure('Panne'));
      await tester.pumpAndSettle();
      expect(find.text('Riz 5 kg'), findsOneWidget);
      expect(find.text(AppTexts.retry), findsNothing);
    });
  });

  group('promotions', () {
    late _MockPromotionBloc bloc;
    setUp(() {
      bloc = _MockPromotionBloc();
      sl.registerFactory<PromotionBloc>(() => bloc);
    });

    testWidgets('échec : message et relance', (tester) async {
      when(() => bloc.state).thenReturn(const PromotionFailure('Panne'));
      await pump(tester, const PromotionScreen());
      expect(find.text(AppTexts.promotionEmpty), findsNothing);
      clearInteractions(bloc);
      await retry(tester);
      verify(() => bloc.add(const LoadPromotionsRequested())).called(1);
    });

    testWidgets('suppression refusée : la liste reste', (tester) async {
      final states = StreamController<PromotionState>();
      addTearDown(states.close);
      final promotion = Promotion(
        id: 'r1',
        productIds: const ['p1'],
        productNames: const ['Riz 5 kg'],
        type: DiscountType.percentage,
        value: 10,
        startDate: DateTime(2026, 10),
        endDate: DateTime(2026, 11),
        createdAt: DateTime(2026, 10),
      );
      whenListen(bloc, states.stream, initialState: PromotionLoaded([promotion]));
      await pump(tester, const PromotionScreen());
      states.add(const PromotionFailure('Panne'));
      await tester.pumpAndSettle();
      expect(find.text('Riz 5 kg'), findsOneWidget);
    });
  });

  testWidgets('utilisateurs, échec : message et relance', (tester) async {
    final bloc = _MockUserBloc();
    sl.registerFactory<UserBloc>(() => bloc);
    when(() => bloc.state).thenReturn(const UserFailure('Panne'));
    await pump(tester, const UserScreen());
    expect(find.text(AppTexts.userEmpty), findsNothing);
    clearInteractions(bloc);
    await retry(tester);
    verify(() => bloc.add(const LoadUsersRequested())).called(1);
  });

  group('serveurs', () {
    late _MockServerBloc bloc;
    late StreamController<ServerState> states;
    setUp(() {
      bloc = _MockServerBloc();
      states = StreamController<ServerState>();
      addTearDown(states.close);
      sl.registerFactory<ServerBloc>(() => bloc);
    });

    testWidgets('chargement puis échec : le chargement laisse place au message et à la relance', (tester) async {
      whenListen(bloc, states.stream, initialState: ServerLoading());
      await pump(tester, const ServerScreen());
      states.add(const ServerFailure('Panne'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Panne'), findsWidgets);
      clearInteractions(bloc);
      await tester.tap(find.text(AppTexts.retry));
      verify(() => bloc.add(const LoadServersRequested())).called(1);
    });

    testWidgets('opération refusée : la liste revient', (tester) async {
      const server = Server(id: 1, name: 'Local', address: '192.168.1.10', isActive: true);
      whenListen(bloc, states.stream, initialState: const ServerLoaded([server]));
      await pump(tester, const ServerScreen());
      states
        ..add(ServerLoading())
        ..add(const ServerFailure('Panne'));
      await tester.pumpAndSettle();
      expect(find.text('Local'), findsOneWidget);
      expect(find.text(AppTexts.retry), findsNothing);
    });
  });

  testWidgets('sauvegardes, échec : message et relance', (tester) async {
    final bloc = _MockBackupBloc();
    sl.registerFactory<BackupBloc>(() => bloc);
    when(() => bloc.state).thenReturn(const BackupLoadFailure('Panne'));
    await pump(tester, const BackupScreen());
    clearInteractions(bloc);
    await retry(tester);
    verify(() => bloc.add(const LoadAutoBackupsRequested())).called(1);
  });

  testWidgets('transferts, échec : envoyés, reçus et boutiques relancent leur propre chargement', (tester) async {
    final transfers = _MockTransferBloc();
    final destinations = _MockDestinationBloc();
    sl
      ..registerFactory<TransferBloc>(() => transfers)
      ..registerFactory<DestinationBloc>(() => destinations);
    when(() => transfers.state).thenReturn(const TransferFailure('Panne'));
    when(() => destinations.state).thenReturn(const DestinationFailure('Panne'));
    await pump(tester, const TransferScreen());

    expect(find.text(AppTexts.transferEmptyHistory), findsNothing);
    clearInteractions(transfers);
    await retry(tester);
    verify(() => transfers.add(const LoadHistoryRequested())).called(1);

    await tester.tap(find.text(AppTexts.transferTabReceived));
    await tester.pump();
    expect(find.text(AppTexts.transferEmptyReceived), findsNothing);
    clearInteractions(transfers);
    await retry(tester);
    verify(() => transfers.add(const LoadPendingRequested())).called(1);

    await tester.tap(find.text(AppTexts.transferShopsTitle));
    await tester.pump();
    clearInteractions(destinations);
    await retry(tester);
    verify(() => destinations.add(const LoadDestinationsRequested())).called(1);
  });

  group('formulaires : choix non chargés, message et relance sous le champ', () {
    late _MockProductBloc products;
    setUp(() {
      products = _MockProductBloc();
      when(() => products.state).thenReturn(const ProductFailure('Panne articles'));
    });

    Future<void> pumpForm(WidgetTester tester, Widget screen) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Comme dans main.dart : ProductBloc est au-dessus de MaterialApp, visible des fenêtres.
      await tester.pumpWidget(
        BlocProvider<ProductBloc>.value(value: products, child: MaterialApp(home: Scaffold(body: screen))),
      );
      await tester.pump();
    }

    testWidgets('envoi de transfert : boutiques et articles', (tester) async {
      final transfers = _MockTransferBloc();
      final destinations = _MockDestinationBloc();
      sl
        ..registerFactory<TransferBloc>(() => transfers)
        ..registerFactory<DestinationBloc>(() => destinations);
      when(() => transfers.state).thenReturn(const HistoryLoaded([]));
      when(() => destinations.state).thenReturn(const DestinationFailure('Panne boutiques'));
      await pumpForm(tester, const TransferScreen());
      await tester.tap(find.text(AppTexts.transferSend));
      await tester.pumpAndSettle();

      expect(find.text('Panne boutiques'), findsOneWidget);
      expect(find.text('Panne articles'), findsOneWidget);
      clearInteractions(destinations);
      clearInteractions(products);
      await tester.tap(find.text(AppTexts.retry).first);
      await tester.tap(find.text(AppTexts.retry).last);
      verify(() => destinations.add(const LoadDestinationsRequested())).called(1);
      verify(() => products.add(const LoadProductsRequested())).called(1);
    });

    testWidgets('promotion : articles', (tester) async {
      final promotions = _MockPromotionBloc();
      sl.registerFactory<PromotionBloc>(() => promotions);
      when(() => promotions.state).thenReturn(const PromotionLoaded([]));
      await pumpForm(tester, const PromotionScreen());
      await tester.tap(find.text(AppTexts.promotionAdd).first);
      await tester.pumpAndSettle();

      expect(find.text('Panne articles'), findsOneWidget);
      clearInteractions(products);
      await tester.tap(find.text(AppTexts.retry));
      verify(() => products.add(const LoadProductsRequested())).called(1);
    });
  });
}
