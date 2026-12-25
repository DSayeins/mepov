import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/app_pressable.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/presentation/views/credit_screen.dart';
import 'package:mepov/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:mepov/features/payment/presentation/views/payment_dialog.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/views/product_screen.dart';
import 'package:mepov/features/promotion/presentation/bloc/promotion_bloc.dart';
import 'package:mepov/features/promotion/presentation/views/promotion_screen.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_screen.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';
import 'package:mepov/features/user/presentation/views/user_form_dialog.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductBloc extends MockBloc<ProductEvent, ProductState> implements ProductBloc {}

class _MockTransferBloc extends MockBloc<TransferEvent, TransferState> implements TransferBloc {}

class _MockDestinationBloc extends MockBloc<DestinationEvent, DestinationState> implements DestinationBloc {}

class _MockPromotionBloc extends MockBloc<PromotionEvent, PromotionState> implements PromotionBloc {}

class _MockUserBloc extends MockBloc<UserEvent, UserState> implements UserBloc {}

class _MockCreditBloc extends MockBloc<CreditEvent, CreditState> implements CreditBloc {}

class _MockPaymentBloc extends MockBloc<PaymentEvent, PaymentState> implements PaymentBloc {}

/// Commandes atteintes avec Tab et déclenchées avec Entrée ou Espace, sans souris.
void main() {
  late _MockProductBloc productBloc;
  final rice = Product(id: 'p1', name: 'Riz', price: 4500, quantity: 50, createdAt: DateTime(2026));
  final oil = Product(id: 'p2', name: 'Huile', price: 1200, quantity: 1, alertThreshold: 5, createdAt: DateTime(2026));
  final debtor = Client(
    id: 'c1',
    name: 'Awa Diop',
    createdAt: DateTime(2026),
    sales: [
      Sale(
        id: 's1',
        type: SaleType.credit,
        status: SaleStatus.deferred,
        total: 9000,
        createdAt: DateTime(2026, 11, 2),
        items: const [
          SaleItem(id: 'i1', saleId: 's1', productId: 'p1', productName: 'Riz parfumé', quantity: 2, unitPrice: 4500),
        ],
      ),
    ],
  );

  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    // Vraie police : celle des tests, plus large, fait déborder les dialogues.
    final sora = FontLoader('Sora')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Sora-Regular.ttf').readAsBytesSync())));
    await sora.load();
    registerFallbackValue(const LoadProductsRequested());
    registerFallbackValue(PayCreditRequested(client: debtor, amount: 1, method: PaymentMethod.cash));
  });

  setUp(() {
    productBloc = _MockProductBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([rice, oil]));
    sl.registerSingleton<UserService>(UserService()..set('Admin', UserRole.admin));
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<ProductBloc>.value(
        value: productBloc,
        child: MaterialApp(theme: AppTheme.light, home: Scaffold(body: screen)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Bouton « ouvrir » qui lance un dialogue.
  Future<void> pumpDialog(WidgetTester tester, void Function(BuildContext) open) async {
    await pump(tester, Builder(builder: (c) => TextButton(onPressed: () => open(c), child: const Text('ouvrir'))));
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  /// Avance avec Tab jusqu'à la commande qui contient [target], puis presse [key].
  Future<void> press(WidgetTester tester, Finder target, [LogicalKeyboardKey key = LogicalKeyboardKey.enter]) async {
    final pressable = tester.element(find.ancestor(of: target, matching: find.byType(AppPressable)).first);
    bool reached() {
      var inside = false;
      primaryFocus?.context?.visitAncestorElements((e) {
        inside = e == pressable;
        return !inside;
      });
      return inside;
    }

    for (var i = 0; i < 40 && !reached(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(reached(), isTrue, reason: 'jamais atteint avec Tab');
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('articles : rafraîchir, puis filtrer « En alerte »', (tester) async {
    await pump(tester, const ProductScreen());
    clearInteractions(productBloc);
    await press(tester, find.descendant(of: find.byType(AppRefreshButton), matching: find.byType(Icon)));
    verify(() => productBloc.add(const LoadProductsRequested())).called(1);

    await press(tester, find.text(AppTexts.productStatsLowStock), LogicalKeyboardKey.space);
    expect(find.text('Huile'), findsOneWidget);
    expect(find.text('Riz'), findsNothing);
  });

  testWidgets('transferts : changer d\'onglet', (tester) async {
    final transferBloc = _MockTransferBloc();
    when(() => transferBloc.state).thenReturn(const HistoryLoaded([]));
    final destinationBloc = _MockDestinationBloc();
    when(() => destinationBloc.state).thenReturn(const DestinationLoaded([]));
    sl
      ..registerFactory<TransferBloc>(() => transferBloc)
      ..registerFactory<DestinationBloc>(() => destinationBloc);
    await pump(tester, const TransferScreen());

    await press(tester, find.text(AppTexts.transferTabReceived));
    expect(find.text(AppTexts.transferEmptyReceived), findsOneWidget);
  });

  testWidgets('crédit : déplier une vente', (tester) async {
    final bloc = _MockCreditBloc();
    whenListen(bloc, Stream<CreditState>.value(CreditLoaded([debtor])), initialState: CreditInitial());
    sl.registerFactory<CreditBloc>(() => bloc);
    await pump(tester, const CreditScreen());
    await tester.tap(find.text('Awa Diop'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Riz parfumé'), findsNothing);

    await press(tester, find.byIcon(Icons.expand_more_rounded));
    expect(find.textContaining('Riz parfumé'), findsOneWidget);
  });

  testWidgets('encaissement d\'un crédit : choisir le mode de paiement', (tester) async {
    final bloc = _MockPaymentBloc();
    when(() => bloc.state).thenReturn(PaymentInitial());
    sl.registerFactory<PaymentBloc>(() => bloc);
    await pumpDialog(tester, (c) => showPaymentDialog(context: c, client: debtor));
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasPrimaryFocus, isTrue);
    await tester.enterText(find.byType(EditableText), '3000');

    await press(tester, find.text(AppTexts.saleCard), LogicalKeyboardKey.space);
    await tester.tap(find.byType(FilledButton));
    final event = verify(() => bloc.add(captureAny())).captured.single as PayCreditRequested;
    expect((event.method, event.amount), (PaymentMethod.card, 3000));
  });

  testWidgets('utilisateur : choisir le rôle', (tester) async {
    final bloc = _MockUserBloc();
    when(() => bloc.state).thenReturn(UserInitial());
    await pump(
      tester,
      BlocProvider<UserBloc>.value(
        value: bloc,
        child: Builder(builder: (c) => TextButton(onPressed: () => UserFormDialog.show(c), child: const Text('ouvrir'))),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    AppPressable role() =>
        tester.widget(find.ancestor(of: find.text(AppTexts.roleAdmin), matching: find.byType(AppPressable)));
    expect(role().chosen, isFalse);

    await press(tester, find.text(AppTexts.roleAdmin));
    expect(role().chosen, isTrue);
  });

  testWidgets('promotion : ouvrir le choix des articles', (tester) async {
    final bloc = _MockPromotionBloc();
    when(() => bloc.state).thenReturn(const PromotionLoaded([]));
    sl.registerFactory<PromotionBloc>(() => bloc);
    await pump(tester, const PromotionScreen());
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();

    await press(tester, find.text(AppTexts.transferSelectProduct));
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
  });
}
