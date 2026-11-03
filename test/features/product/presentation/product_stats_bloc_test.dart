import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:mepov/features/product/domain/usecases/get_product_stats.dart';
import 'package:mepov/features/product/presentation/bloc/product_stats_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetProductStats extends Mock implements GetProductStats {}

void main() {
  late _MockGetProductStats getProductStats;

  setUpAll(() => registerFallbackValue(ProductSalesSort.quantity));

  setUp(() => getProductStats = _MockGetProductStats());

  ProductStatsBloc buildBloc() => ProductStatsBloc(getProductStats: getProductStats);

  const stats = ProductStats(bestSellers: [ProductSalesStat(productId: 'p1', productName: 'Riz 5 kg', quantitySold: 8)]);

  blocTest<ProductStatsBloc, ProductStatsState>(
    'charge les statistiques de la période et du critère demandés',
    build: buildBloc,
    setUp: () => when(
      () => getProductStats(from: DateTime(2026, 10), to: DateTime(2026, 11), sort: ProductSalesSort.revenue),
    ).thenAnswer((_) async => const Right(stats)),
    act: (bloc) => bloc.add(
      LoadProductStatsRequested(from: DateTime(2026, 10), to: DateTime(2026, 11), sort: ProductSalesSort.revenue),
    ),
    expect: () => [ProductStatsLoading(), const ProductStatsLoaded(stats)],
  );

  blocTest<ProductStatsBloc, ProductStatsState>(
    'échec de chargement → ProductStatsFailure avec le message de l\'échec',
    build: buildBloc,
    setUp: () => when(
      () => getProductStats(from: any(named: 'from'), to: any(named: 'to'), sort: any(named: 'sort')),
    ).thenAnswer((_) async => const Left(DatabaseFailure(message: 'ko'))),
    act: (bloc) => bloc.add(const LoadProductStatsRequested()),
    expect: () => [ProductStatsLoading(), const ProductStatsFailure('ko')],
  );
}
