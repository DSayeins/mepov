import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/sidebar_settings.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreditCount extends MockCubit<int> implements CreditCountCubit {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSyncBloc extends MockBloc<SyncEvent, SyncState> implements SyncBloc {}

class _MockClosureGuard extends Mock implements ClosureGuard {}

void main() {
  late UserService userService;
  late _MockClosureGuard closureGuard;

  setUp(() {
    userService = UserService();
    closureGuard = _MockClosureGuard();
    sl.registerSingleton<ClosureGuard>(closureGuard);
    sl.registerSingleton<UserService>(userService);
    sl.registerSingleton<ShopService>(ShopService());
    FlutterSecureStorage.setMockInitialValues({});
    sl.registerSingleton<SidebarSettings>(SidebarSettings(const FlutterSecureStorage()));
    sl.registerSingleton<SyncStatusService>(SyncStatusService());
  });

  tearDown(() => sl.reset());

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final creditCount = _MockCreditCount();
    when(() => creditCount.state).thenReturn(0);
    when(creditCount.load).thenAnswer((_) async {});
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(AuthInitial());
    final syncBloc = _MockSyncBloc();
    when(() => syncBloc.state).thenReturn(SyncInitial());

    GoRoute page(String path, String name) => GoRoute(path: path, builder: (_, _) => Text(name));
    final router = GoRouter(
      initialLocation: AppRoutes.products,
      routes: [
        ShellRoute(
          builder: (_, _, child) => AppShell(child: child),
          routes: [
            page(AppRoutes.home, 'page accueil'),
            page(AppRoutes.products, 'page articles'),
            page(AppRoutes.sales, 'page vente'),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CreditCountCubit>.value(value: creditCount),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SyncBloc>.value(value: syncBloc),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  Future<void> pressCtrl(WidgetTester tester, LogicalKeyboardKey digit) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(digit);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  testWidgets('Ctrl+3 ouvre la troisième entrée de la barre latérale (Vente)', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpShell(tester);
    expect(find.text('page articles'), findsOneWidget);

    await pressCtrl(tester, LogicalKeyboardKey.digit3);

    expect(find.text('page vente'), findsOneWidget);
  });

  testWidgets('Ctrl+1 ouvre le tableau de bord', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpShell(tester);

    await pressCtrl(tester, LogicalKeyboardKey.digit1);

    expect(find.text('page accueil'), findsOneWidget);
  });

  testWidgets('la garde de clôture démarre avec le shell et s\'arrête à sa fermeture', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpShell(tester);
    verify(() => closureGuard.start()).called(1);
    verifyNever(() => closureGuard.stop());

    await tester.pumpWidget(const SizedBox());
    verify(() => closureGuard.stop()).called(1);
  });
}
