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

  Future<GoRouter> pumpBar(WidgetTester tester, {DateTime Function() now = DateTime.now}) async {
    tester.view.physicalSize = const Size(1366, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Widget page(String name) => Scaffold(body: Text(name));
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => Scaffold(body: AppTopBar(now: now))),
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

  testWidgets('horloge à la minute : rien n\'est redessiné dans la même minute', (tester) async {
    var now = DateTime(2026, 11, 2, 9, 5, 10);
    await pumpBar(tester, now: () => now);
    final before = tester.widget<Text>(find.text('09:05'));

    now = DateTime(2026, 11, 2, 9, 5, 59);
    await tester.pump(const Duration(seconds: 3));

    expect(identical(tester.widget<Text>(find.text('09:05')), before), isTrue);
  });

  testWidgets('horloge : nouvelle minute et nouveau jour affichés, sans reconstruire la barre', (tester) async {
    var now = DateTime(2026, 11, 2, 23, 59, 58);
    await pumpBar(tester, now: () => now);
    // Texte du fil d'Ariane : une reconstruction de la barre en créerait une nouvelle instance.
    final before = tester.widget<Text>(find.text(AppTexts.navDashboard));

    now = DateTime(2026, 11, 3);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('00:00'), findsOneWidget);
    expect(find.textContaining(' 3 '), findsOneWidget);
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
