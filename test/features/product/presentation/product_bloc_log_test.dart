import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/product/domain/usecases/create_product.dart';
import 'package:mepov/features/product/domain/usecases/delete_product.dart';
import 'package:mepov/features/product/domain/usecases/export_products.dart';
import 'package:mepov/features/product/domain/usecases/get_all_products.dart';
import 'package:mepov/features/product/domain/usecases/update_product.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetAll extends Mock implements GetAllProducts {}

class _MockCreate extends Mock implements CreateProduct {}

class _MockUpdate extends Mock implements UpdateProduct {}

class _MockDelete extends Mock implements DeleteProduct {}

class _MockExport extends Mock implements ExportProducts {}

class _MockLog extends Mock implements ActivityLogService {}

void main() {
  late _MockGetAll getAll;
  late _MockDelete delete;
  late _MockLog log;

  final rice = Product(id: 'p1', name: 'Riz 5 kg', price: 4500, quantity: 10, createdAt: DateTime(2026, 10));

  setUpAll(() => registerFallbackValue(ActivityAction.login));

  setUp(() {
    getAll = _MockGetAll();
    delete = _MockDelete();
    log = _MockLog();
    when(() => getAll()).thenAnswer((_) async => Right([rice]));
    when(() => delete(any())).thenAnswer((_) async => const Right(unit));
    when(() => log.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  ProductBloc buildBloc() => ProductBloc(
    getAllProducts: getAll,
    createProduct: _MockCreate(),
    updateProduct: _MockUpdate(),
    deleteProduct: delete,
    exportProducts: _MockExport(),
    activityLogService: log,
  );

  blocTest<ProductBloc, ProductState>(
    'la suppression est journalisée avec le nom du produit',
    build: buildBloc,
    seed: () => ProductLoaded([rice]),
    act: (bloc) => bloc.add(const DeleteProductRequested('p1')),
    verify: (_) => verify(() => log.log(ActivityAction.productDeleted, details: 'Riz 5 kg')).called(1),
  );
}
