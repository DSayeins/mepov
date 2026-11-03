import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetDashboard extends Mock implements GetDashboard {}

void main() {
  late _MockGetDashboard getDashboard;

  setUp(() => getDashboard = _MockGetDashboard());

  DashboardBloc buildBloc() => DashboardBloc(getDashboard: getDashboard);

  const data = DashboardData(
    salesCount: 3,
    clientsCount: 2,
    ca: 12000,
    totalEncaisse: 9000,
    creditsCount: 1,
    creditsAmount: 3000,
    lowStockCount: 2,
    topProducts: [TopProduct(productName: 'Riz 5 kg', quantitySold: 4)],
    recentSales: [],
    stats: {11: 12000},
  );

  blocTest<DashboardBloc, DashboardState>(
    'charge les indicateurs',
    build: buildBloc,
    setUp: () => when(() => getDashboard()).thenAnswer((_) async => const Right(data)),
    act: (bloc) => bloc.add(const LoadDashboardRequested()),
    expect: () => [DashboardLoading(), const DashboardLoaded(data)],
  );

  blocTest<DashboardBloc, DashboardState>(
    "échec de chargement → DashboardFailure avec le message de l'échec",
    build: buildBloc,
    setUp: () => when(() => getDashboard()).thenAnswer((_) async => const Left(DatabaseFailure(message: 'ko'))),
    act: (bloc) => bloc.add(const LoadDashboardRequested()),
    expect: () => [DashboardLoading(), const DashboardFailure('ko')],
  );
}
