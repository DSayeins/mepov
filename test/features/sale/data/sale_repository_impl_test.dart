import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/sale/data/datasource/sale_local_datasource.dart';
import 'package:mepov/features/sale/data/repository/sale_repository_impl.dart';
import 'package:mepov/features/sale/data/service/sale_export_service.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements SaleLocalDatasource {}

class _MockTicket extends Mock implements SaleTicketService {}

void main() {
  final sale = Sale(
    id: 's1',
    type: SaleType.sale,
    status: SaleStatus.completed,
    total: 4500,
    createdAt: DateTime(2026, 11, 2),
    paymentMethod: PaymentMethod.cash,
  );

  setUpAll(() => registerFallbackValue(sale));

  test("la vente est enregistrée au nom de l'utilisateur connecté", () async {
    final datasource = _MockDatasource();
    when(() => datasource.create(any())).thenAnswer((_) async {});
    final repository = SaleRepositoryImpl(
      localDatasource: datasource,
      exportService: const SaleExportService(),
      ticketService: _MockTicket(),
      userService: UserService()..set('Awa', UserRole.cashier, id: 7),
    );

    await repository.create(sale);

    final saved = verify(() => datasource.create(captureAny())).captured.single as Sale;
    expect((saved.userId, saved.userName), ('7', 'Awa'));
  });
}
