# Dashboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implémenter l'écran tableau de bord qui affiche les stats du jour (ventes, CA, crédits, stock faible) via un endpoint `/dashboard` unique.

**Architecture:** Clean Architecture — datasource → repository → use case → BLoC → view. Aucun cache local (le dashboard est toujours frais). La vue est un fichier unique avec des widgets privés.

**Tech Stack:** Flutter, flutter_bloc, get_it, dartz, dio, equatable, intl

---

## Fichiers à créer / modifier

| Action   | Fichier |
|----------|---------|
| Créer    | `lib/cores/models/dashboard_data.dart` |
| Créer    | `lib/features/dashboard/data/datasource/dashboard_remote_datasource.dart` |
| Créer    | `lib/features/dashboard/domain/repository/dashboard_repository.dart` |
| Créer    | `lib/features/dashboard/data/repository/dashboard_repository_impl.dart` |
| Créer    | `lib/features/dashboard/domain/usecases/get_dashboard.dart` |
| Créer    | `lib/features/dashboard/presentation/bloc/dashboard_bloc.dart` |
| Créer    | `lib/features/dashboard/presentation/bloc/dashboard_event.dart` |
| Créer    | `lib/features/dashboard/presentation/bloc/dashboard_state.dart` |
| Créer    | `lib/features/dashboard/presentation/views/dashboard_screen.dart` |
| Créer    | `lib/cores/di/modules/dashboard_module.dart` |
| Modifier | `lib/cores/network/api_endpoints.dart` |
| Modifier | `lib/cores/helpers/app_texts.dart` |
| Modifier | `lib/cores/di/service_locator.dart` |
| Modifier | `lib/cores/router/app_router.dart` |

---

## Task 1 — Modèles

**Files:**
- Create: `lib/cores/models/dashboard_data.dart`

- [ ] **Créer `dashboard_data.dart`**

```dart
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/sale.dart';

class TopProduct extends Equatable {
  const TopProduct({required this.productName, required this.quantitySold});

  final String productName;
  final int quantitySold;

  factory TopProduct.fromMap(Map<String, dynamic> map) => TopProduct(
    productName:  map['product_name'] as String,
    quantitySold: map['quantity_sold'] as int,
  );

  @override
  List<Object> get props => [productName, quantitySold];
}

class DashboardData extends Equatable {
  const DashboardData({
    required this.salesCount,
    required this.clientsCount,
    required this.ca,
    required this.totalEncaisse,
    required this.creditsCount,
    required this.creditsAmount,
    required this.lowStockCount,
    required this.topProducts,
    required this.recentSales,
  });

  final int salesCount;
  final int clientsCount;
  final int ca;
  final int totalEncaisse;
  final int creditsCount;
  final int creditsAmount;
  final int lowStockCount;
  final List<TopProduct> topProducts;
  final List<Sale> recentSales;

  factory DashboardData.fromMap(Map<String, dynamic> map) => DashboardData(
    salesCount:    map['sales_count']    as int,
    clientsCount:  map['clients_count']  as int,
    ca:            map['ca']             as int,
    totalEncaisse: map['total_encaisse'] as int,
    creditsCount:  map['credits_count']  as int,
    creditsAmount: map['credits_amount'] as int,
    lowStockCount: map['low_stock_count'] as int,
    topProducts: (map['top_products'] as List<dynamic>)
        .map((e) => TopProduct.fromMap(e as Map<String, dynamic>))
        .toList(),
    recentSales: (map['recent_sales'] as List<dynamic>)
        .map((e) => Sale.fromMap(e as Map<String, dynamic>))
        .toList(),
  );

  @override
  List<Object> get props => [
    salesCount, clientsCount, ca, totalEncaisse,
    creditsCount, creditsAmount, lowStockCount,
    topProducts, recentSales,
  ];
}
```

- [ ] **Commit**
```bash
git add lib/cores/models/dashboard_data.dart
git commit -m "feat: modele DashboardData et TopProduct"
```

---

## Task 2 — AppTexts + ApiEndpoints

**Files:**
- Modify: `lib/cores/helpers/app_texts.dart`
- Modify: `lib/cores/network/api_endpoints.dart`

- [ ] **Ajouter les clés AppTexts** — après la ligne `dashboardStats` :

```dart
  static const String dashboardSales      = 'Ventes';
  static const String dashboardClients    = 'Clients';
  static const String dashboardCA         = 'Chiffre d\'affaires';
  static const String dashboardEncaisse   = 'Encaissé';
  static const String dashboardCredits    = 'Crédits en attente';
  static const String dashboardLowStock   = 'Stock faible';
  static const String dashboardRecent     = 'Dernières ventes';
  static const String dashboardQty        = 'Qté vendue';
  static const String dashboardRetry      = 'Réessayer';
```

- [ ] **Ajouter l'endpoint** dans `api_endpoints.dart` — après la section Credits :

```dart
  // ── Dashboard ─────────────────────────────
  static const String dashboard = '/dashboard';
```

- [ ] **Commit**
```bash
git add lib/cores/helpers/app_texts.dart lib/cores/network/api_endpoints.dart
git commit -m "feat: textes et endpoint dashboard"
```

---

## Task 3 — Couche data

**Files:**
- Create: `lib/features/dashboard/data/datasource/dashboard_remote_datasource.dart`
- Create: `lib/features/dashboard/domain/repository/dashboard_repository.dart`
- Create: `lib/features/dashboard/data/repository/dashboard_repository_impl.dart`

- [ ] **Créer `dashboard_remote_datasource.dart`**

```dart
import 'package:dio/dio.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class DashboardRemoteDatasource {
  DashboardRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<DashboardData> get() async {
    final response = await _dio.get(ApiEndpoints.dashboard);
    return DashboardData.fromMap(response.data['data'] as Map<String, dynamic>);
  }
}
```

- [ ] **Créer `dashboard_repository.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';

abstract class DashboardRepository {
  Future<Either<Failure, DashboardData>> getDashboard();
}
```

- [ ] **Créer `dashboard_repository_impl.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required DashboardRemoteDatasource remoteDatasource})
      : _remote = remoteDatasource;

  final DashboardRemoteDatasource _remote;

  @override
  Future<Either<Failure, DashboardData>> getDashboard() async {
    try {
      return Right(await _remote.get());
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }
}
```

- [ ] **Commit**
```bash
git add lib/features/dashboard/data/ lib/features/dashboard/domain/repository/
git commit -m "feat: couche data dashboard"
```

---

## Task 4 — Use case + BLoC

**Files:**
- Create: `lib/features/dashboard/domain/usecases/get_dashboard.dart`
- Create: `lib/features/dashboard/presentation/bloc/dashboard_bloc.dart`
- Create: `lib/features/dashboard/presentation/bloc/dashboard_event.dart`
- Create: `lib/features/dashboard/presentation/bloc/dashboard_state.dart`

- [ ] **Créer `get_dashboard.dart`**

```dart
import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';

class GetDashboard {
  const GetDashboard(this._repository);

  final DashboardRepository _repository;

  Future<Either<Failure, DashboardData>> call() => _repository.getDashboard();
}
```

- [ ] **Créer `dashboard_event.dart`**

```dart
part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object> get props => [];
}

final class LoadDashboardRequested extends DashboardEvent {
  const LoadDashboardRequested();
}
```

- [ ] **Créer `dashboard_state.dart`**

```dart
part of 'dashboard_bloc.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object> get props => [];
}

final class DashboardInitial extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.data);

  final DashboardData data;

  @override
  List<Object> get props => [data];
}

final class DashboardFailure extends DashboardState {
  const DashboardFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
```

- [ ] **Créer `dashboard_bloc.dart`**

```dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required GetDashboard getDashboard})
      : _getDashboard = getDashboard,
        super(DashboardInitial()) {
    on<LoadDashboardRequested>(_onLoad);
  }

  final GetDashboard _getDashboard;

  Future<void> _onLoad(
    LoadDashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    final result = await _getDashboard();
    result.fold(
      (failure) => emit(DashboardFailure(failure.message)),
      (data)    => emit(DashboardLoaded(data)),
    );
  }
}
```

- [ ] **Commit**
```bash
git add lib/features/dashboard/domain/usecases/ lib/features/dashboard/presentation/bloc/
git commit -m "feat: usecase et bloc dashboard"
```

---

## Task 5 — Vue

**Files:**
- Create: `lib/features/dashboard/presentation/views/dashboard_screen.dart`

- [ ] **Créer `dashboard_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';

// ─────────────────────────────────────────────
//  DASHBOARD SCREEN
// ─────────────────────────────────────────────

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardBloc>()..add(const LoadDashboardRequested()),
      child: const _DashboardView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppSpacing.xl),
              Expanded(child: _buildBody(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final today = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.dashboardTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(today, style: AppTextStyles.bodySm),
          ],
        ),
        const Spacer(),
        AppRefreshButton(
          onTap: () => context.read<DashboardBloc>().add(const LoadDashboardRequested()),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, DashboardState state) {
    if (state is DashboardLoading || state is DashboardInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is DashboardFailure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.message, style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => context.read<DashboardBloc>().add(const LoadDashboardRequested()),
              child: Text(AppTexts.dashboardRetry),
            ),
          ],
        ),
      );
    }
    if (state is DashboardLoaded) {
      return _buildContent(state.data);
    }
    return const SizedBox.shrink();
  }

  Widget _buildContent(DashboardData data) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatGrid(data),
          const SizedBox(height: AppSpacing.xl),
          _buildLists(data),
        ],
      ),
    );
  }

  Widget _buildStatGrid(DashboardData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.dashboardStats, style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: _StatCard(label: AppTexts.dashboardSales,    value: '${data.salesCount}',                       icon: Icons.receipt_long_outlined,          color: AppColors.accent)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _StatCard(label: AppTexts.dashboardClients,  value: '${data.clientsCount}',                     icon: Icons.people_outline,                 color: AppColors.accent)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _StatCard(label: AppTexts.dashboardCA,       value: Convert.numberToDisplay(data.ca),            icon: Icons.trending_up_rounded,            color: AppColors.success)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _StatCard(label: AppTexts.dashboardEncaisse, value: Convert.numberToDisplay(data.totalEncaisse), icon: Icons.payments_outlined,              color: AppColors.success)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _StatCard(label: AppTexts.dashboardCredits,  value: '${data.creditsCount} clients · ${Convert.numberToDisplay(data.creditsAmount)}', icon: Icons.hourglass_empty_rounded, color: AppColors.warning)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _StatCard(label: AppTexts.dashboardLowStock, value: '${data.lowStockCount} article${data.lowStockCount > 1 ? "s" : ""}',              icon: Icons.warning_amber_rounded,   color: AppColors.danger)),
            const SizedBox(width: AppSpacing.md),
            const Expanded(child: SizedBox()),
            const SizedBox(width: AppSpacing.md),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

  Widget _buildLists(DashboardData data) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _TopProductsPanel(products: data.topProducts)),
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: _RecentSalesPanel(sales: data.recentSales)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  STAT CARD
// ─────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8)),
                const SizedBox(height: 4),
                Text(value, style: AppTextStyles.amount, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TOP PRODUCTS PANEL
// ─────────────────────────────────────────────

class _TopProductsPanel extends StatelessWidget {
  const _TopProductsPanel({required this.products});

  final List<TopProduct> products;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(title: AppTexts.dashboardBestSellers, icon: Icons.star_outline_rounded),
          const Divider(height: 1),
          _buildHeader(),
          const Divider(height: 1),
          if (products.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm)),
            )
          else
            ...products.asMap().entries.map((e) => Column(
              children: [
                _TopProductRow(rank: e.key + 1, product: e.value),
                if (e.key < products.length - 1) const Divider(height: 1, color: AppColors.divider),
              ],
            )),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    const style = TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8);
    return Container(
      height: 36,
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          const SizedBox(width: 24),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(AppTexts.saleItemProduct.toUpperCase(), style: style)),
          SizedBox(width: 80, child: Text(AppTexts.dashboardQty.toUpperCase(), style: style, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

class _TopProductRow extends StatelessWidget {
  const _TopProductRow({required this.rank, required this.product});

  final int rank;
  final TopProduct product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text('$rank', style: AppTextStyles.bodySm),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(product.productName, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis)),
          SizedBox(
            width: 80,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
                decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Text('${product.quantitySold}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  RECENT SALES PANEL
// ─────────────────────────────────────────────

class _RecentSalesPanel extends StatelessWidget {
  const _RecentSalesPanel({required this.sales});

  final List<Sale> sales;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(title: AppTexts.dashboardRecent, icon: Icons.access_time_rounded),
          const Divider(height: 1),
          _buildHeader(),
          const Divider(height: 1),
          if (sales.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm)),
            )
          else
            ...sales.asMap().entries.map((e) => Column(
              children: [
                _RecentSaleRow(sale: e.value),
                if (e.key < sales.length - 1) const Divider(height: 1, color: AppColors.divider),
              ],
            )),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    const style = TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8);
    return Container(
      height: 36,
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(AppTexts.saleDate.toUpperCase(), style: style)),
          Expanded(flex: 2, child: Text(AppTexts.saleTotal.toUpperCase(), style: style, textAlign: TextAlign.right)),
          SizedBox(width: 70, child: Text(AppTexts.saleType.toUpperCase(), style: style, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

class _RecentSaleRow extends StatelessWidget {
  const _RecentSaleRow({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final (Color color, Color bg) = switch (sale.type) {
      SaleType.sale   => (AppColors.accent, AppColors.accentSoft),
      SaleType.credit => (AppColors.warning, AppColors.warningSoft),
    };
    final label = switch (sale.type) {
      SaleType.sale   => AppTexts.saleCaisse,
      SaleType.credit => AppTexts.saleCredit,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(DateFormat('HH:mm', 'fr_FR').format(sale.createdAt), style: AppTextStyles.body)),
          Expanded(flex: 2, child: Text(Convert.numberToDisplay(sale.total), style: AppTextStyles.amount, textAlign: TextAlign.right)),
          SizedBox(
            width: 70,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PANEL HEADER
// ─────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.sm),
          Text(title, style: AppTextStyles.h3),
        ],
      ),
    );
  }
}
```

- [ ] **Commit**
```bash
git add lib/features/dashboard/presentation/views/dashboard_screen.dart
git commit -m "feat: vue tableau de bord"
```

---

## Task 6 — DI + Router

**Files:**
- Create: `lib/cores/di/modules/dashboard_module.dart`
- Modify: `lib/cores/di/service_locator.dart`
- Modify: `lib/cores/router/app_router.dart`

- [ ] **Créer `dashboard_module.dart`**

```dart
import 'package:get_it/get_it.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:mepov/features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';

void registerDashboard(GetIt sl) {
  sl.registerLazySingleton<DashboardRemoteDatasource>(
    () => DashboardRemoteDatasource(dio: sl()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton(() => GetDashboard(sl()));
  sl.registerFactory(() => DashboardBloc(getDashboard: sl()));
}
```

- [ ] **Enregistrer dans `service_locator.dart`**

Ajouter l'import :
```dart
import 'package:mepov/cores/di/modules/dashboard_module.dart';
```

Ajouter l'appel dans `setupLocator()` après `registerPayment(sl)` :
```dart
registerDashboard(sl);
```

- [ ] **Câbler le router dans `app_router.dart`**

Ajouter l'import :
```dart
import 'package:mepov/features/dashboard/presentation/views/dashboard_screen.dart';
```

Remplacer la route `/home` :
```dart
GoRoute(path: AppRoutes.home, builder: (_, _) => const DashboardScreen()),
```

- [ ] **Commit final**
```bash
git add lib/cores/di/modules/dashboard_module.dart lib/cores/di/service_locator.dart lib/cores/router/app_router.dart
git commit -m "feat: DI et router tableau de bord"
```

---

## Self-Review

- ✅ `DashboardData` couvre tous les champs du spec
- ✅ `TopProduct` défini en Task 1, utilisé correctement en Task 5
- ✅ `LoadDashboardRequested` dispatché au `create` du `BlocProvider` — pas besoin d'`initState`
- ✅ Route `/home` câblée en Task 6
- ✅ Tous les imports sont cohérents entre les tasks
- ✅ `AppTexts.dashboardRetry` ajouté en Task 2, utilisé en Task 5
- ✅ Gestion d'erreur avec bouton "Réessayer" en Task 5
- ✅ État vide géré dans les deux panels
