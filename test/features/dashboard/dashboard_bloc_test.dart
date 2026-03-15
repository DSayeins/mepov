import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/dashboard_stats.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';

// ─────────────────────────────────────────────
//  MOCK
// ─────────────────────────────────────────────

class MockDashboardController extends Mock implements DashboardController {}

// ─────────────────────────────────────────────
//  FIXTURES
// ─────────────────────────────────────────────

final _now = DateTime(2026, 3, 13);

final _stats = DashboardStats(
  dailyRevenue: 150000,
  weeklyRevenue: 800000,
  monthlyRevenue: 3200000,
  totalSales: 12,
  outOfStockProducts: const [],
  nearThresholdProducts: const [],
  recentSales: const [],
  cashierNumber: 'CASH-5',
  averageCartValue: 12500.0,
  growthRate: 15.5,
  totalCreditRemaining: 45000,
  activeCreditsCount: 3,
  lastUpdate: _now,
);

final _statsWithOutOfStock = DashboardStats(
  dailyRevenue: 80000,
  weeklyRevenue: 500000,
  monthlyRevenue: 2000000,
  totalSales: 5,
  outOfStockProducts: [
    Product(
      id: 1,
      name: 'Riz 5kg',
      description: '',
      barcode: '123',
      quantity: 0,
      price: 5000,
      alert: 10,
      date: _now,
    ),
    Product(
      id: 2,
      name: 'Huile 1L',
      description: '',
      barcode: '456',
      quantity: 2,
      price: 2500,
      alert: 5,
      date: _now,
    ),
  ],
  nearThresholdProducts: const [],
  recentSales: [
    Sale(
      id: 1,
      brut: 15000,
      discount: 0,
      net: 15000,
      status: 'payé',
      type: 'vente',
      remain: 0,
      date: _now,
    ),
  ],
  cashierNumber: 'CASH-5',
  averageCartValue: 16000.0,
  growthRate: -5.2,
  totalCreditRemaining: 120000,
  activeCreditsCount: 8,
  lastUpdate: _now,
);

// ─────────────────────────────────────────────
//  TESTS
// ─────────────────────────────────────────────

void main() {
  late MockDashboardController controller;

  setUp(() {
    controller = MockDashboardController();
  });

  group('DashboardBloc', () {
    // ── État initial ──────────────────────────

    test('état initial est DashboardInitial', () {
      expect(
        DashboardBloc(controller).state,
        const DashboardInitial(),
      );
    });

    // ── DashboardInit — succès ────────────────

    blocTest<DashboardBloc, DashboardState>(
      'DashboardInit → [Loading, Loaded] avec stats correctes',
      build: () {
        when(() => controller.getStats()).thenAnswer((_) async => _stats);
        return DashboardBloc(controller);
      },
      act: (bloc) => bloc.add(const DashboardInit()),
      expect: () => [
        const DashboardLoading(),
        DashboardLoaded(_stats),
      ],
      verify: (_) => verify(() => controller.getStats()).called(1),
    );

    // ── DashboardInit — ruptures de stock ─────

    blocTest<DashboardBloc, DashboardState>(
      'DashboardInit → Loaded avec produits en rupture',
      build: () {
        when(() => controller.getStats()).thenAnswer((_) async => _statsWithOutOfStock);
        return DashboardBloc(controller);
      },
      act: (bloc) => bloc.add(const DashboardInit()),
      expect: () => [
        const DashboardLoading(),
        DashboardLoaded(_statsWithOutOfStock),
      ],
      verify: (bloc) {
        final state = bloc.state as DashboardLoaded;
        expect(state.stats.outOfStockCount, equals(2));
        expect(state.stats.growthRate, isNegative);
      },
    );

    // ── DashboardInit — erreur DB ─────────────

    blocTest<DashboardBloc, DashboardState>(
      'DashboardInit → [Loading, Error] si getStats() lève une exception',
      build: () {
        when(() => controller.getStats()).thenThrow(
          const CustomException(message: 'Erreur de connexion à la base de données'),
        );
        return DashboardBloc(controller);
      },
      act: (bloc) => bloc.add(const DashboardInit()),
      expect: () => [
        const DashboardLoading(),
        const DashboardError('Erreur de connexion à la base de données'),
      ],
    );

    // ── DashboardRefresh ──────────────────────

    blocTest<DashboardBloc, DashboardState>(
      'DashboardRefresh → recharge et émet [Loading, Loaded]',
      build: () {
        when(() => controller.getStats()).thenAnswer((_) async => _stats);
        return DashboardBloc(controller);
      },
      act: (bloc) async {
        bloc.add(const DashboardInit());
        await Future.delayed(Duration.zero);
        bloc.add(const DashboardRefresh());
      },
      expect: () => [
        const DashboardLoading(),
        DashboardLoaded(_stats),
        const DashboardLoading(),
        DashboardLoaded(_stats),
      ],
      verify: (_) => verify(() => controller.getStats()).called(2),
    );

    // ── DashboardRefresh après erreur ─────────

    blocTest<DashboardBloc, DashboardState>(
      'DashboardRefresh récupère après une erreur',
      build: () {
        var callCount = 0;
        when(() => controller.getStats()).thenAnswer((_) async {
          callCount++;
          if (callCount == 1) throw const CustomException(message: 'Timeout');
          return _stats;
        });
        return DashboardBloc(controller);
      },
      act: (bloc) async {
        bloc.add(const DashboardInit());
        await Future.delayed(Duration.zero);
        bloc.add(const DashboardRefresh());
      },
      expect: () => [
        const DashboardLoading(),
        const DashboardError('Timeout'),
        const DashboardLoading(),
        DashboardLoaded(_stats),
      ],
    );

    // ── Données KPI ───────────────────────────

    blocTest<DashboardBloc, DashboardState>(
      'les KPIs de _stats sont cohérents avec les fixtures',
      build: () {
        when(() => controller.getStats()).thenAnswer((_) async => _stats);
        return DashboardBloc(controller);
      },
      act: (bloc) => bloc.add(const DashboardInit()),
      verify: (bloc) {
        final state = bloc.state as DashboardLoaded;
        expect(state.stats.dailyRevenue, equals(150000));
        expect(state.stats.totalSales, equals(12));
        expect(state.stats.outOfStockCount, equals(0));
        expect(state.stats.averageCartValue, equals(12500.0));
        expect(state.stats.growthRate, isPositive);
        expect(state.stats.cashierNumber, equals('CASH-5'));
      },
    );
  });
}
