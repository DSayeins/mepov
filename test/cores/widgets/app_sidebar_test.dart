import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreditCount extends MockCubit<int> implements CreditCountCubit {}

void main() {
  late UserService userService;
  late _MockCreditCount creditCount;

  setUp(() {
    userService = UserService();
    sl.registerSingleton<UserService>(userService);
    creditCount = _MockCreditCount();
    when(() => creditCount.state).thenReturn(0);
  });

  tearDown(() => sl.reset());

  Future<void> pumpSidebar(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: location,
      routes: [GoRoute(path: '/:a/:b/:c', builder: (_, _) => const Scaffold(body: AppSidebar()))],
    );
    await tester.pumpWidget(
      BlocProvider<CreditCountCubit>.value(value: creditCount, child: MaterialApp.router(routerConfig: router)),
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
    expect(find.text(AppTexts.navServer), findsOneWidget);
  });

  testWidgets('administrateur : toutes les entrées', (tester) async {
    userService.set('Admin', UserRole.admin);
    await pumpSidebar(tester, '/products/p1/movements');

    expect(find.text(AppTexts.navSectionAdmin.toUpperCase()), findsOneWidget);
    expect(find.text(AppTexts.navUsers), findsOneWidget);
    expect(find.text(AppTexts.navCashierHistory), findsOneWidget);
  });
}
