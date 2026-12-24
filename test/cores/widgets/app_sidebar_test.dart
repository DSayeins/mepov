import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/sidebar_settings.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreditCount extends MockCubit<int> implements CreditCountCubit {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late UserService userService;
  late _MockCreditCount creditCount;
  late _MockAuthBloc authBloc;

  setUp(() {
    userService = UserService();
    sl.registerSingleton<UserService>(userService);
    FlutterSecureStorage.setMockInitialValues({});
    sl.registerSingleton<SidebarSettings>(SidebarSettings(const FlutterSecureStorage()));
    creditCount = _MockCreditCount();
    when(() => creditCount.state).thenReturn(0);
    authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(AuthInitial());
  });

  tearDown(() => sl.reset());

  Future<void> pumpSidebar(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const Scaffold(body: Text('accueil'))),
        GoRoute(path: '/:a/:b/:c', builder: (_, _) => const Scaffold(body: AppSidebar())),
      ],
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CreditCountCubit>.value(value: creditCount),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  FontWeight? weightOf(WidgetTester tester, String label) => tester.widget<Text>(find.text(label)).style?.fontWeight;

  testWidgets('mouvements d\'un produit : « Articles » est la section active', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpSidebar(tester, '/products/3f9c2a1b-0000-4000-8000-123456789abc/movements');

    expect(weightOf(tester, AppTexts.navProducts), FontWeight.w600);
    expect(weightOf(tester, AppTexts.navDashboard), FontWeight.w400);
  });

  testWidgets('caissier : sections et entrées d\'administration masquées', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpSidebar(tester, '/products/p1/movements');

    expect(find.text(AppTexts.navSectionAdmin.toUpperCase()), findsNothing);
    expect(find.text(AppTexts.navUsers), findsNothing);
    expect(find.text(AppTexts.navCashierHistory), findsNothing);
    expect(find.text(AppTexts.navClosure), findsOneWidget);
    expect(find.text(AppTexts.navServer), findsOneWidget);
  });

  testWidgets('clavier : Tab puis Entrée ouvre la première section', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpSidebar(tester, '/products/p1/movements');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('accueil'), findsOneWidget);
  });

  testWidgets('clavier : la déconnexion est atteignable et demande confirmation', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpSidebar(tester, '/products/p1/movements');

    // Caissier : 5 entrées principales, 4 finances (dont la clôture), Réduire, Serveur, puis Déconnexion.
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.authLogoutConfirm), findsOneWidget);
  });

  testWidgets('info-bulle : raccourci Ctrl+N selon l\'ordre affiché', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpSidebar(tester, '/products/p1/movements');

    String? shortcutOf(String label) =>
        tester.widget<Tooltip>(find.ancestor(of: find.text(label), matching: find.byType(Tooltip))).message;

    expect(shortcutOf(AppTexts.navDashboard), AppTexts.navShortcut(1));
    expect(shortcutOf(AppTexts.navSales), AppTexts.navShortcut(3));
  });

  testWidgets('administrateur : toutes les entrées', (tester) async {
    userService.set('Admin', UserRole.admin);
    await pumpSidebar(tester, '/products/p1/movements');

    expect(find.text(AppTexts.navSectionAdmin.toUpperCase()), findsOneWidget);
    expect(find.text(AppTexts.navUsers), findsOneWidget);
    expect(find.text(AppTexts.navCashierHistory), findsOneWidget);
  });

  double barWidth(WidgetTester tester) => tester.getSize(find.byType(AppSidebar)).width;

  testWidgets('réduite : icônes seules, noms en info-bulle, badge des crédits visible', (tester) async {
    userService.set('Admin', UserRole.admin);
    when(() => creditCount.state).thenReturn(128);
    await pumpSidebar(tester, '/products/p1/movements');
    expect(barWidth(tester), AppSidebar.width);

    await tester.tap(find.text(AppTexts.navCollapse));
    await tester.pumpAndSettle();

    expect(barWidth(tester), AppSidebar.collapsedWidth);
    expect(find.text(AppTexts.navSales), findsNothing);
    expect(find.text(AppTexts.navSectionAdmin.toUpperCase()), findsNothing);
    expect(find.byTooltip(AppTexts.navLabelWithShortcut(AppTexts.navSales, AppTexts.navShortcut(3))), findsOneWidget);
    expect(find.byTooltip(AppTexts.navLogout), findsOneWidget);
    expect(find.text('128'), findsOneWidget);

    // Lecteur d'écran : l'icône porte le nom, et la section active est signalée.
    expect(
      tester.getSemantics(find.bySemanticsLabel(AppTexts.navProducts)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: true, hasTapAction: true),
    );

    await tester.tap(find.byTooltip(AppTexts.navExpand));
    await tester.pumpAndSettle();
    expect(barWidth(tester), AppSidebar.width);
    expect(find.text(AppTexts.navSales), findsOneWidget);
  });

  testWidgets('réduite : une icône ouvre sa section', (tester) async {
    userService.set('Awa', UserRole.cashier);
    sl<SidebarSettings>().collapsed.value = true;
    await pumpSidebar(tester, '/products/p1/movements');

    await tester.tap(find.byTooltip(AppTexts.navLabelWithShortcut(AppTexts.navDashboard, AppTexts.navShortcut(1))));
    await tester.pumpAndSettle();

    expect(find.text('accueil'), findsOneWidget);
  });

  test('menu réduit : choix retrouvé au lancement suivant', () async {
    await sl<SidebarSettings>().toggle();

    final nextLaunch = SidebarSettings(const FlutterSecureStorage());
    await nextLaunch.load();
    expect(nextLaunch.collapsed.value, isTrue);
  });
}
