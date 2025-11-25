part of 'dashboard_bloc.dart';

sealed class DashboardState {}

final class DashboardInitial extends DashboardState {}

final class DashboardLoadingCashier extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardLoadingLastSale extends DashboardState {}

final class DashboardLoadingProducts extends DashboardState {}

final class DashboardProvideCashier extends DashboardState {
  final Cashier cashier;

  DashboardProvideCashier(this.cashier);
}

final class DashboardProvideProducts extends DashboardState {
  final List<Product> products;

  DashboardProvideProducts(this.products);
}

final class DashboardProvideLastSale extends DashboardState {
  final List<Sale> sales;

  DashboardProvideLastSale(this.sales);
}

final class DashboardValue extends DashboardState {
  final Cashier? register;
  final int count;

  DashboardValue(this.register, this.count);
}

final class DashboardFailure extends DashboardState {
  final String message;

  DashboardFailure(this.message);
}
