import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockSyncBloc extends MockBloc<SyncEvent, SyncState> implements SyncBloc {}

void main() {
  late _MockSyncBloc syncBloc;
  late SyncStatusService status;

  setUp(() {
    syncBloc = _MockSyncBloc();
    when(() => syncBloc.state).thenReturn(SyncInitial());
    status = SyncStatusService();
    sl.registerSingleton<SyncStatusService>(status);
    sl.registerSingleton<ShopService>(ShopService());
    sl.registerSingleton<UserService>(UserService());
  });

  tearDown(() => sl.reset());

  Future<GoRouter> pumpBar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Widget page(String name) => Scaffold(body: Text(name));
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const Scaffold(body: AppTopBar())),
        GoRoute(path: AppRoutes.transfers, builder: (_, _) => page('transferts')),
        GoRoute(path: AppRoutes.serverConfig, builder: (_, _) => page('serveurs')),
      ],
    );
    await tester.pumpWidget(
      BlocProvider<SyncBloc>.value(value: syncBloc, child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pump();
    return router;
  }

  testWidgets('transfert refusé : badge dédié ; un clic le marque lu et ouvre les transferts', (tester) async {
    status.report(const SyncTransferRejected(productName: 'Savon', toShop: 'Boutique B'));
    await pumpBar(tester);

    expect(find.text(AppTexts.syncTransferRejected), findsOneWidget);
    await tester.tap(find.text(AppTexts.syncTransferRejected));
    await tester.pumpAndSettle();

    expect(find.text('transferts'), findsOneWidget);
    expect(status.issue.value, isNull);
  });

  testWidgets('connexion expirée : accessible au clavier (Tab puis Entrée) vers l\'écran Serveurs', (tester) async {
    status.report(const SyncUnauthorized());
    await pumpBar(tester);

    expect(find.text(AppTexts.syncBlocked), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('serveurs'), findsOneWidget);
  });

  testWidgets('horloge : le tic de chaque seconde ne reconstruit pas le reste de la barre', (tester) async {
    await pumpBar(tester);
    // Texte du fil d'Ariane : une reconstruction de la barre en créerait une nouvelle instance.
    final before = tester.widget<Text>(find.text(AppTexts.navDashboard));

    await tester.pump(const Duration(seconds: 3));

    expect(identical(tester.widget<Text>(find.text(AppTexts.navDashboard)), before), isTrue);
  });

  testWidgets('bouton de synchronisation : accessible au clavier', (tester) async {
    await pumpBar(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    verify(() => syncBloc.add(const SyncRequested())).called(1);
  });
}
