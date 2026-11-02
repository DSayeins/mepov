import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/expense/domain/usecases/create_expense.dart';
import 'package:mepov/features/expense/domain/usecases/delete_expense.dart';
import 'package:mepov/features/expense/domain/usecases/export_expenses.dart';
import 'package:mepov/features/expense/domain/usecases/get_expenses.dart';
import 'package:mepov/features/expense/domain/usecases/update_expense.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense_category/domain/usecases/export_expense_category_summary.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/sale/domain/usecases/create_sale.dart';
import 'package:mepov/features/sale/domain/usecases/export_sale_product_summary.dart';
import 'package:mepov/features/sale/domain/usecases/export_sales.dart';
import 'package:mepov/features/sale/domain/usecases/get_sale_items.dart';
import 'package:mepov/features/sale/domain/usecases/get_sales_by_shop.dart';
import 'package:mepov/features/sale/domain/usecases/print_sale_ticket.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/first_setup/domain/usecases/create_admin_user.dart';
import 'package:mepov/features/first_setup/domain/usecases/mark_configured.dart';
import 'package:mepov/features/first_setup/domain/usecases/save_server.dart';
import 'package:mepov/features/first_setup/domain/usecases/save_shop.dart';
import 'package:mepov/features/first_setup/presentation/bloc/first_setup_bloc.dart';
import 'package:mepov/features/server/domain/usecases/activate_server.dart';
import 'package:mepov/features/server/domain/usecases/add_server.dart';
import 'package:mepov/features/server/domain/usecases/delete_server.dart';
import 'package:mepov/features/server/domain/usecases/get_all_servers.dart';
import 'package:mepov/features/server/domain/usecases/update_server.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';
import 'package:mepov/features/user/domain/usecases/create_user.dart';
import 'package:mepov/features/user/domain/usecases/delete_user.dart';
import 'package:mepov/features/user/domain/usecases/get_users.dart';
import 'package:mepov/features/user/domain/usecases/update_user.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockLog extends Mock implements ActivityLogService {}

class _MockGetExpenses extends Mock implements GetExpenses {}

class _MockCreateExpense extends Mock implements CreateExpense {}

class _MockDeleteExpense extends Mock implements DeleteExpense {}

class _MockGetSales extends Mock implements GetSalesByShop {}

class _MockCreateSale extends Mock implements CreateSale {}

/// Journalisation des opérations ajoutées au point 4 de docs/todo/log.md.
void main() {
  late _MockLog log;

  final taxi = Expense(
    id: 'd1',
    amount: 2000,
    category: 'Transport',
    createdAt: DateTime(2026, 10, 12),
    paymentMethod: PaymentMethod.wave,
  );

  setUpAll(() {
    registerFallbackValue(ActivityAction.login);
    registerFallbackValue(taxi);
    registerFallbackValue(const Shop(id: 'x', name: 'x'));
    registerFallbackValue(Sale(id: 'x', type: SaleType.sale, status: SaleStatus.completed, total: 0, createdAt: DateTime(2026)));
  });

  setUp(() {
    log = _MockLog();
    when(() => log.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  group('dépenses', () {
    late _MockGetExpenses getExpenses;
    late _MockCreateExpense createExpense;
    late _MockDeleteExpense deleteExpense;

    setUp(() {
      getExpenses = _MockGetExpenses();
      createExpense = _MockCreateExpense();
      deleteExpense = _MockDeleteExpense();
      when(() => getExpenses()).thenAnswer((_) async => Right([taxi]));
      when(() => createExpense(any())).thenAnswer((_) async => const Right(unit));
      when(() => deleteExpense(any())).thenAnswer((_) async => const Right(null));
    });

    ExpenseBloc build() => ExpenseBloc(
      getExpenses: getExpenses,
      createExpense: createExpense,
      updateExpense: _MockUpdateExpense(),
      deleteExpense: deleteExpense,
      exportExpenses: _MockExportExpenses(),
      exportCategorySummary: _MockExportSummary(),
      activityLogService: log,
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'création : catégorie, montant et moyen de paiement',
      build: build,
      act: (bloc) => bloc.add(CreateExpenseRequested(taxi)),
      verify: (_) => verify(() => log.log(ActivityAction.expenseCreated, details: 'Transport · 2 000 · Wave')).called(1),
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'suppression : la dépense est décrite à partir de la liste chargée',
      build: build,
      seed: () => ExpenseLoaded([taxi]),
      act: (bloc) => bloc.add(const DeleteExpenseRequested('d1')),
      verify: (_) => verify(() => log.log(ActivityAction.expenseDeleted, details: 'Transport · 2 000 · Wave')).called(1),
    );
  });

  group('ventes', () {
    late _MockCreateSale createSale;

    setUp(() {
      createSale = _MockCreateSale();
      when(() => createSale(any())).thenAnswer((_) async => const Right(unit));
    });

    SaleBloc build() {
      final getSales = _MockGetSales();
      when(() => getSales(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) async => const Right([]));
      return SaleBloc(
        getSalesByShop: getSales,
        getSaleItems: _MockGetSaleItems(),
        createSale: createSale,
        exportSales: _MockExportSales(),
        exportSaleProductSummary: _MockExportSaleSummary(),
        printSaleTicket: _MockPrintSaleTicket(),
        activityLogService: log,
      );
    }

    blocTest<SaleBloc, SaleState>(
      'un remboursement est journalisé comme tel, avec montant et moyen de paiement',
      build: build,
      act: (bloc) => bloc.add(
        CreateSaleRequested(
          Sale(
            id: 'r1',
            type: SaleType.refund,
            status: SaleStatus.completed,
            total: 1500,
            createdAt: DateTime(2026, 10, 12),
            paymentMethod: PaymentMethod.cash,
          ),
        ),
      ),
      verify: (_) {
        verify(() => log.log(ActivityAction.refundCreated, details: 'Ticket n° R1 · 1 500 · Espèces')).called(1);
        verifyNever(() => log.log(ActivityAction.saleCreated, details: any(named: 'details')));
      },
    );

    Sale sale(SaleType type, {PaymentMethod? method}) => Sale(
      id: 's1',
      type: type,
      status: type == SaleType.credit ? SaleStatus.deferred : SaleStatus.completed,
      total: 12500,
      createdAt: DateTime(2026, 10, 12),
      paymentMethod: method,
    );

    blocTest<SaleBloc, SaleState>(
      'vente au comptant : montant et moyen de paiement',
      build: build,
      act: (bloc) => bloc.add(CreateSaleRequested(sale(SaleType.sale, method: PaymentMethod.wave))),
      verify: (_) => verify(() => log.log(ActivityAction.saleCreated, details: 'Ticket n° S1 · 12 500 · Wave')).called(1),
    );

    blocTest<SaleBloc, SaleState>(
      'vente à crédit : montant et mention du crédit',
      build: build,
      act: (bloc) => bloc.add(CreateSaleRequested(sale(SaleType.credit))),
      verify: (_) => verify(() => log.log(ActivityAction.saleCreated, details: 'Ticket n° S1 · 12 500 · Crédit')).called(1),
    );

    Payment part(PaymentMethod method, int amount) =>
        Payment(id: '', saleId: 's1', amount: amount, paymentMethod: method, createdAt: DateTime(2026, 10, 12));

    blocTest<SaleBloc, SaleState>(
      'vente en plusieurs modes : le montant de chaque mode',
      build: build,
      act: (bloc) => bloc.add(
        CreateSaleRequested(
          sale(SaleType.sale).copyWith(payments: [part(PaymentMethod.cash, 10000), part(PaymentMethod.wave, 2500)]),
        ),
      ),
      verify: (_) => verify(
        () => log.log(ActivityAction.saleCreated, details: 'Ticket n° S1 · 12 500 · Espèces 10 000 + Wave 2 500'),
      ).called(1),
    );

    blocTest<SaleBloc, SaleState>(
      'vente à crédit avec acompte : l\'acompte et son mode',
      build: build,
      act: (bloc) => bloc.add(
        CreateSaleRequested(sale(SaleType.credit).copyWith(payments: [part(PaymentMethod.cash, 5000)])),
      ),
      verify: (_) => verify(
        () => log.log(ActivityAction.saleCreated, details: 'Ticket n° S1 · 12 500 · Crédit · Acompte Espèces 5 000'),
      ).called(1),
    );
  });

  group('utilisateurs', () {
    final awa = User(id: 4, name: 'Awa', username: 'awa', passwordHash: 'x', role: UserRole.cashier);

    blocTest<UserBloc, UserState>(
      'suppression : le nom de l\'utilisateur est relevé avant la suppression',
      build: () {
        final getUsers = _MockGetUsers();
        final deleteUser = _MockDeleteUser();
        when(() => getUsers()).thenAnswer((_) async => const Right([]));
        when(() => deleteUser(any())).thenAnswer((_) async => const Right(unit));
        return UserBloc(
          getUsers: getUsers,
          createUser: _MockCreateUser(),
          updateUser: _MockUpdateUser(),
          deleteUser: deleteUser,
          activityLogService: log,
        );
      },
      seed: () => UserLoaded([awa]),
      act: (bloc) => bloc.add(const DeleteUserRequested(4)),
      verify: (_) => verify(() => log.log(ActivityAction.userDeleted, details: 'Awa')).called(1),
    );
  });

  group('serveurs et configuration', () {
    const central = Server(id: 2, name: 'Centrale', address: '192.168.1.10', isActive: false);

    blocTest<ServerBloc, ServerState>(
      'suppression d\'un serveur : nom et adresse relevés avant la suppression',
      build: () {
        final getAll = _MockGetAllServers();
        final delete = _MockDeleteServer();
        when(() => getAll()).thenAnswer((_) async => const Right([]));
        when(() => delete(any())).thenAnswer((_) async => const Right(unit));
        return ServerBloc(
          getAllServers: getAll,
          addServer: _MockAddServer(),
          updateServer: _MockUpdateServer(),
          activateServer: _MockActivateServer(),
          deleteServer: delete,
          dio: Dio(),
          activityLogService: log,
        );
      },
      seed: () => const ServerLoaded([central]),
      act: (bloc) => bloc.add(const DeleteServerRequested(2)),
      verify: (_) => verify(() => log.log(ActivityAction.serverDeleted, details: 'Centrale (192.168.1.10)')).called(1),
    );

    blocTest<FirstSetupBloc, FirstSetupState>(
      'fin de la configuration initiale : nom de la boutique',
      build: () {
        final saveShop = _MockSaveShop();
        final markConfigured = _MockMarkConfigured();
        when(() => saveShop(any())).thenAnswer((_) async => const Right(null));
        when(() => markConfigured()).thenAnswer((_) async => const Right(null));
        return FirstSetupBloc(
          createAdminUser: _MockCreateAdminUser(),
          saveServer: _MockSaveServer(),
          saveShop: saveShop,
          markConfigured: markConfigured,
          activityLogService: log,
        );
      },
      act: (bloc) => bloc.add(const FirstSetupShopSubmitted(Shop(id: 'b1', name: 'Boutique Plateau'))),
      verify: (_) => verify(() => log.log(ActivityAction.firstSetupCompleted, details: 'Boutique Plateau')).called(1),
    );
  });
}

class _MockUpdateExpense extends Mock implements UpdateExpense {}

class _MockExportExpenses extends Mock implements ExportExpenses {}

class _MockExportSummary extends Mock implements ExportExpenseCategorySummary {}

class _MockGetSaleItems extends Mock implements GetSaleItems {}

class _MockExportSales extends Mock implements ExportSales {}

class _MockExportSaleSummary extends Mock implements ExportSaleProductSummary {}

class _MockPrintSaleTicket extends Mock implements PrintSaleTicket {}

class _MockGetUsers extends Mock implements GetUsers {}

class _MockCreateUser extends Mock implements CreateUser {}

class _MockUpdateUser extends Mock implements UpdateUser {}

class _MockDeleteUser extends Mock implements DeleteUser {}

class _MockGetAllServers extends Mock implements GetAllServers {}

class _MockAddServer extends Mock implements AddServer {}

class _MockUpdateServer extends Mock implements UpdateServer {}

class _MockActivateServer extends Mock implements ActivateServer {}

class _MockDeleteServer extends Mock implements DeleteServer {}

class _MockCreateAdminUser extends Mock implements CreateAdminUser {}

class _MockSaveServer extends Mock implements SaveServer {}

class _MockSaveShop extends Mock implements SaveShop {}

class _MockMarkConfigured extends Mock implements MarkConfigured {}
