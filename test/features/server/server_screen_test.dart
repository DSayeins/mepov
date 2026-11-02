import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';
import 'package:mepov/features/server/presentation/views/server_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockServerBloc extends MockBloc<ServerEvent, ServerState> implements ServerBloc {}

void main() {
  late UserService userService;
  late _MockServerBloc serverBloc;

  const active = Server(id: 1, name: 'Distant', address: 'falabi-corporation.com', isActive: true);
  const spare = Server(id: 2, name: 'Local', address: '192.168.1.10', isActive: false);

  setUp(() {
    userService = UserService();
    sl.registerSingleton<UserService>(userService);
    serverBloc = _MockServerBloc();
    sl.registerFactory<ServerBloc>(() => serverBloc);
  });

  tearDown(() => sl.reset());

  Future<void> pumpScreen(WidgetTester tester, List<Server> servers) async {
    tester.view.physicalSize = const Size(1366, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => serverBloc.state).thenReturn(ServerLoaded(servers));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ServerScreen())));
    await tester.pump();
  }

  testWidgets('caissier : peut se reconnecter, ne peut ni ajouter, ni activer, ni modifier, ni supprimer',
      (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpScreen(tester, [active, spare]);

    expect(find.text(AppTexts.authLoginButton), findsOneWidget);
    expect(find.text(AppTexts.serverAdd), findsNothing);
    expect(find.text(AppTexts.serverActivate), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
  });

  testWidgets('caissier sans serveur : invité à s\'adresser à un administrateur', (tester) async {
    userService.set('Awa', UserRole.cashier);
    await pumpScreen(tester, []);

    expect(find.text(AppTexts.serverEmptyNotAdmin), findsOneWidget);
    expect(find.text(AppTexts.serverAdd), findsNothing);
  });

  testWidgets('administrateur : toutes les actions', (tester) async {
    userService.set('Admin', UserRole.admin);
    await pumpScreen(tester, [active, spare]);

    expect(find.text(AppTexts.authLoginButton), findsOneWidget);
    expect(find.text(AppTexts.serverAdd), findsOneWidget);
    expect(find.text(AppTexts.serverActivate), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));
    expect(find.byIcon(Icons.delete_outline_rounded), findsNWidgets(2));
  });
}
